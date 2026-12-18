import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../providers/app_providers.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _selectedCategory = 'All';
  static const _categories = ['All', 'Chicken', 'Seafood', 'Vegetarian', 'Dessert'];

  @override
  void dispose() { _searchDebounce?.cancel(); _searchController.dispose(); super.dispose(); }

  void _search(String value) {
    _searchDebounce?.cancel();
    ref.read(searchQueryProvider.notifier).state = value.trim();
    ref.invalidate(recipeListProvider);
  }

  void _searchAsYouType(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () => _search(value));
  }

  void _toggleFavorite(Recipe recipe) {
    final isSaved = (ref.read(favoritesProvider).valueOrNull ?? const <Recipe>[])
        .any((item) => item.id == recipe.id);
    unawaited(ref.read(favoritesProvider.notifier).toggle(recipe));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(isSaved ? 'Removed from your recipe book' : 'Saved to your recipe book'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1300),
      ));
  }

  List<Recipe> _filter(List<Recipe> recipes) {
    if (_selectedCategory == 'All') return recipes;
    return recipes.where((recipe) => recipe.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipeListProvider);
    final favorites = ref.watch(favoritesProvider).valueOrNull ?? const <Recipe>[];
    final colors = Theme.of(context).colorScheme;
    return SafeArea(child: CustomScrollView(slivers: [
      SliverPadding(padding: const EdgeInsets.fromLTRB(22, 17, 22, 5), sliver: SliverToBoxAdapter(child: Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(15)),
          child: const Icon(Icons.spa_rounded, color: Colors.white, size: 24)),
        const SizedBox(width: 11),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('MEALMIND', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2.1, fontWeight: FontWeight.w800)),
          Text('Your kitchen, your rhythm', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
        ]),
        const Spacer(),
        IconButton.filledTonal(onPressed: () => context.go('/favorites'), icon: Badge(isLabelVisible: favorites.isNotEmpty,
          label: Text('${favorites.length}'), child: const Icon(Icons.favorite_border_rounded))),
      ]))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(22, 24, 22, 14), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('A good meal\nstarts right here.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(height: 1.08, letterSpacing: -1.1)),
        const SizedBox(height: 9),
        Text('Find something lovely to make today.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 22),
        TextField(controller: _searchController, onChanged: _searchAsYouType, onSubmitted: _search, textInputAction: TextInputAction.search,
          decoration: InputDecoration(hintText: 'Try “salmon” or “pasta”…', prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton(onPressed: () => _search(_searchController.text), icon: const Icon(Icons.arrow_forward_rounded)))),
      ]))),
      SliverToBoxAdapter(child: SizedBox(height: 47, child: ListView.separated(padding: const EdgeInsets.symmetric(horizontal: 22), scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) { final category = _categories[index]; final selected = category == _selectedCategory;
          return ChoiceChip(label: Text(category), selected: selected, onSelected: (_) => setState(() => _selectedCategory = category)); },
        separatorBuilder: (_, index) => const SizedBox(width: 9), itemCount: _categories.length))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(22, 23, 22, 12), sliver: SliverToBoxAdapter(child: Row(children: [
        Expanded(child: Text(_sectionTitle(ref.watch(searchQueryProvider), _selectedCategory), style: Theme.of(context).textTheme.titleLarge)),
        TextButton.icon(onPressed: () { _searchController.clear(); _search(''); }, icon: const Icon(Icons.refresh_rounded, size: 18), label: const Text('Refresh')),
      ]))),
      recipes.when(
        loading: () => const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator())),
        error: (error, _) => SliverFillRemaining(hasScrollBody: false, child: _StatusPanel(
          icon: Icons.wifi_off_rounded, title: 'Recipes didn’t load', message: _errorMessage(error),
          action: FilledButton.icon(onPressed: () => ref.invalidate(recipeListProvider), icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')))),
        data: (items) { final visible = _filter(items);
          if (visible.isEmpty) return SliverFillRemaining(hasScrollBody: false, child: _StatusPanel(
            icon: Icons.soup_kitchen_outlined, title: items.isEmpty ? 'No recipes found' : 'Nothing in this category',
            message: items.isEmpty ? 'Try another search and see what turns up.' : 'Pick another category to keep exploring.',
            action: items.isEmpty ? TextButton(onPressed: () { _searchController.clear(); _search(''); }, child: const Text('Show inspiration')) : const SizedBox.shrink()));
          return SliverPadding(padding: const EdgeInsets.fromLTRB(22, 0, 22, 100), sliver: SliverLayoutBuilder(builder: (context, constraints) {
            final width = constraints.crossAxisExtent;
            final count = width > 1000 ? 4 : width > 650 ? 3 : 2;
            return SliverGrid.builder(itemCount: visible.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: count, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: width < 400 ? .73 : .79),
              itemBuilder: (context, index) { final recipe = visible[index];
                return RecipeCard(recipe: recipe, onTap: () => context.push('/recipe/${recipe.id}'), trailing: _FavoriteButton(
                  active: favorites.any((item) => item.id == recipe.id), onPressed: () => _toggleFavorite(recipe)));
              });
          }));
        },
      ),
    ]));
  }

  String _errorMessage(Object error) {
    if (error.toString().contains('SocketException') || error.toString().contains('connection')) return 'Check your internet connection, then try again.';
    return 'Something went wrong while fetching recipes. Please try again.';
  }

  String _sectionTitle(String query, String category) {
    if (query.isNotEmpty) return 'Search results';
    if (category == 'All') return 'Today’s inspiration';
    return '$category ideas';
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.active, required this.onPressed});
  final bool active;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white.withValues(alpha: .94), shape: const CircleBorder(), child: IconButton(
        tooltip: active ? 'Remove from saved recipes' : 'Save recipe', onPressed: onPressed,
        icon: AnimatedSwitcher(duration: const Duration(milliseconds: 220), transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
          child: Icon(active ? Icons.favorite_rounded : Icons.favorite_border_rounded, key: ValueKey(active),
              color: active ? const Color(0xFFDB5C4D) : const Color(0xFF26332A), size: 20))));
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.icon, required this.title, required this.message, required this.action});
  final IconData icon; final String title; final String message; final Widget action;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 16),
    Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 7),
    Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 15), action,
  ])));
}
