import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../providers/app_providers.dart';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipeId, this.recipePreview});
  final String recipeId;
  final Recipe? recipePreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(recipeDetailProvider(recipeId));
    return Scaffold(body: detail.when(
      loading: () => recipePreview == null
          ? const Center(child: CircularProgressIndicator())
          : _DetailContent(recipe: recipePreview!, isSaved: ref.watch(favoritesProvider).valueOrNull?.any((item) => item.id == recipeId) ?? false,
              onFavorite: () => ref.read(favoritesProvider.notifier).toggle(recipePreview!), isPreview: true),
      error: (error, _) => recipePreview != null
          ? _DetailContent(recipe: recipePreview!, isSaved: ref.watch(favoritesProvider).valueOrNull?.any((item) => item.id == recipeId) ?? false,
              onFavorite: () => ref.read(favoritesProvider.notifier).toggle(recipePreview!), isPreview: true)
          : _DetailError(message: _message(error), onRetry: () => ref.invalidate(recipeDetailProvider(recipeId))),
      data: (recipe) => _DetailContent(recipe: recipe,
          isSaved: ref.watch(favoritesProvider).valueOrNull?.any((item) => item.id == recipe.id) ?? false,
          onFavorite: () => ref.read(favoritesProvider.notifier).toggle(recipe)),
    ));
  }

  String _message(Object error) => error.toString().contains('SocketException')
      ? 'Check your internet connection and try again.' : 'We couldn’t load this recipe. Please try again.';
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.recipe, required this.isSaved, required this.onFavorite, this.isPreview = false});
  final Recipe recipe; final bool isSaved; final VoidCallback onFavorite; final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final instructionSteps = recipe.instructions.split(RegExp(r'\r?\n')).map((step) => step.trim()).where((step) => step.isNotEmpty).toList();
    if (instructionSteps.isEmpty && recipe.instructions.trim().isNotEmpty) {
      instructionSteps.addAll(recipe.instructions.split(RegExp(r'(?<=[.!?])\s+')).map((step) => step.trim()).where((step) => step.isNotEmpty));
    }
    return CustomScrollView(slivers: [
      SliverAppBar(expandedHeight: 330, pinned: true, leading: Padding(padding: const EdgeInsets.all(8), child: IconButton.filledTonal(
        onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded))),
        actions: [Padding(padding: const EdgeInsets.only(right: 10), child: IconButton.filledTonal(
          tooltip: isSaved ? 'Remove from favorites' : 'Save to favorites', onPressed: onFavorite,
          icon: Icon(isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: isSaved ? const Color(0xFFDB5C4D) : null)))],
        flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: [
          Image.network(recipe.thumbnailUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Image.asset('assets/images/meal_placeholder.png', fit: BoxFit.cover)),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0x33000000), Colors.transparent, Color(0x99000000)], stops: [0, .35, 1]))),
        ]))),
      SliverPadding(padding: const EdgeInsets.fromLTRB(23, 25, 23, 50), sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (recipe.category.isNotEmpty) _InfoChip(icon: Icons.restaurant_menu_rounded, text: recipe.category),
          if (recipe.area.isNotEmpty) _InfoChip(icon: Icons.public_rounded, text: recipe.area),
        ]),
        const SizedBox(height: 15),
        Text(recipe.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(height: 1.1, letterSpacing: -.7)),
        const SizedBox(height: 10),
        Text('A delicious idea for your next meal.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant)),
        if (isPreview) const Padding(padding: EdgeInsets.only(top: 12), child: Text('Full details will appear when you’re connected.', style: TextStyle(fontStyle: FontStyle.italic))),
        const SizedBox(height: 27),
        Row(children: [Icon(Icons.shopping_basket_outlined, color: colors.primary), const SizedBox(width: 9), Text('What you’ll need', style: Theme.of(context).textTheme.titleLarge)]),
        const SizedBox(height: 14),
        if (recipe.ingredients.isEmpty) const Text('Ingredient details are unavailable right now.')
        else ...recipe.ingredients.map((ingredient) => Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.circle, size: 7, color: colors.primary), const SizedBox(width: 11), Expanded(child: Text(ingredient, style: Theme.of(context).textTheme.bodyLarge)),
        ]))),
        const SizedBox(height: 22),
        Row(children: [Icon(Icons.menu_book_rounded, color: colors.primary), const SizedBox(width: 9), Text('Let’s make it', style: Theme.of(context).textTheme.titleLarge)]),
        const SizedBox(height: 15),
        if (instructionSteps.isEmpty) const Text('Cooking instructions are not available for this recipe yet.')
        else ...instructionSteps.asMap().entries.map((entry) => Padding(padding: const EdgeInsets.only(bottom: 17), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 29, height: 29, alignment: Alignment.center, decoration: BoxDecoration(color: colors.secondaryContainer, shape: BoxShape.circle),
            child: Text('${entry.key + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: colors.onSecondaryContainer))),
          const SizedBox(width: 12), Expanded(child: Text(entry.value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5))),
        ]))),
        if (recipe.tags.isNotEmpty) ...[
          const SizedBox(height: 12), Wrap(spacing: 8, runSpacing: 8, children: recipe.tags.map((tag) => Chip(label: Text(tag))).toList()),
        ],
      ]))),
    ]);
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});
  final IconData icon; final String text;
  @override
  Widget build(BuildContext context) => Chip(avatar: Icon(icon, size: 16), label: Text(text), visualDensity: VisualDensity.compact);
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});
  final String message; final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => SafeArea(child: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)),
    const Icon(Icons.restaurant_outlined, size: 50), const SizedBox(height: 14),
    Text('This recipe is taking a break', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8),
    Text(message, textAlign: TextAlign.center), const SizedBox(height: 16),
    FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')),
  ]))));
}
