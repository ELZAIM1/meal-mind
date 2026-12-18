import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../providers/app_providers.dart';
import '../widgets/recipe_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favoritesProvider);
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
        child: CustomScrollView(slivers: [
      SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 17, 22, 26),
          sliver: SliverToBoxAdapter(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                IconButton(
                    onPressed: () => context.go('/home'),
                    icon: const Icon(Icons.arrow_back_rounded)),
                const SizedBox(height: 10),
                Text('Your little\nrecipe book.',
                    style: Theme.of(context)
                        .textTheme
                        .headlineLarge
                        ?.copyWith(height: 1.06, letterSpacing: -1)),
                const SizedBox(height: 8),
                Text('The ones you want to make again.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: colors.onSurfaceVariant)),
              ]))),
      saved.when(
        loading: () => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator())),
        error: (_, __) => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('Couldn’t load saved recipes.'))),
        data: (recipes) => recipes.isEmpty
            ? SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyFavorites(onExplore: () => context.go('/home')))
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
                sliver: SliverLayoutBuilder(builder: (context, constraints) {
                  final width = constraints.crossAxisExtent;
                  final count = width > 1000
                      ? 4
                      : width > 650
                          ? 3
                          : 2;
                  return SliverGrid.builder(
                      itemCount: recipes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: count,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: width < 400 ? .73 : .79),
                      itemBuilder: (context, index) {
                        final recipe = recipes[index];
                        return RecipeCard(
                            recipe: recipe,
                            onTap: () => context.push('/recipe/${recipe.id}'),
                            trailing: _RemoveButton(
                                onPressed: () => ref
                                    .read(favoritesProvider.notifier)
                                    .toggle(recipe)));
                      });
                })),
      ),
    ]));
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onExplore});
  final VoidCallback onExplore;
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    shape: BoxShape.circle),
                child: const Icon(Icons.bookmark_add_outlined, size: 40)),
            const SizedBox(height: 18),
            Text('A little room for favorites',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Tap the heart on any recipe and it’ll be waiting here.',
                textAlign: TextAlign.center),
            const SizedBox(height: 17),
            FilledButton(
                onPressed: onExplore, child: const Text('Find a recipe')),
          ])));
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.white.withValues(alpha: .94),
      shape: const CircleBorder(),
      child: IconButton(
          tooltip: 'Remove from saved recipes',
          onPressed: onPressed,
          icon: const Icon(Icons.favorite_rounded,
              color: Color(0xFFDB5C4D), size: 20)));
}
