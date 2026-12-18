import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../providers/app_providers.dart';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen(
      {super.key, required this.recipeId, this.recipePreview});
  final String recipeId;
  final Recipe? recipePreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(recipeDetailProvider(recipeId));
    return Scaffold(
        body: detail.when(
      loading: () => recipePreview == null
          ? const Center(child: CircularProgressIndicator())
          : _DetailContent(
              recipe: recipePreview!,
              isSaved: ref
                      .watch(favoritesProvider)
                      .valueOrNull
                      ?.any((item) => item.id == recipeId) ??
                  false,
              onFavorite: () => _toggleFavorite(context, ref, recipePreview!),
              isPreview: true),
      error: (error, _) => recipePreview != null
          ? _DetailContent(
              recipe: recipePreview!,
              isSaved: ref
                      .watch(favoritesProvider)
                      .valueOrNull
                      ?.any((item) => item.id == recipeId) ??
                  false,
              onFavorite: () => _toggleFavorite(context, ref, recipePreview!),
              isPreview: true)
          : _DetailError(
              message: _message(error),
              onRetry: () => ref.invalidate(recipeDetailProvider(recipeId))),
      data: (recipe) => _DetailContent(
          recipe: recipe,
          isSaved: ref
                  .watch(favoritesProvider)
                  .valueOrNull
                  ?.any((item) => item.id == recipe.id) ??
              false,
          onFavorite: () => _toggleFavorite(context, ref, recipe)),
    ));
  }

  void _toggleFavorite(BuildContext context, WidgetRef ref, Recipe recipe) {
    final isSaved =
        (ref.read(favoritesProvider).valueOrNull ?? const <Recipe>[])
            .any((item) => item.id == recipe.id);
    unawaited(ref.read(favoritesProvider.notifier).toggle(recipe));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(isSaved
            ? 'Removed from your recipe book'
            : 'Saved to your recipe book'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1300),
      ));
  }

  String _message(Object error) => error.toString().contains('SocketException')
      ? 'Check your internet connection and try again.'
      : 'We couldn’t load this recipe. Please try again.';
}

class _DetailContent extends StatelessWidget {
  const _DetailContent(
      {required this.recipe,
      required this.isSaved,
      required this.onFavorite,
      this.isPreview = false});
  final Recipe recipe;
  final bool isSaved;
  final VoidCallback onFavorite;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final instructionSteps = recipe.instructions
        .split(RegExp(r'\r?\n'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
    if (instructionSteps.isEmpty && recipe.instructions.trim().isNotEmpty) {
      instructionSteps.addAll(recipe.instructions
          .split(RegExp(r'(?<=[.!?])\s+'))
          .map((step) => step.trim())
          .where((step) => step.isNotEmpty));
    }
    return CustomScrollView(slivers: [
      SliverAppBar(
          expandedHeight: 330,
          pinned: true,
          leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded))),
          actions: [
            Padding(
                padding: const EdgeInsets.only(right: 10),
                child: IconButton.filledTonal(
                    tooltip:
                        isSaved ? 'Remove from favorites' : 'Save to favorites',
                    onPressed: onFavorite,
                    icon: Icon(
                        isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isSaved ? const Color(0xFFDB5C4D) : null)))
          ],
          flexibleSpace: FlexibleSpaceBar(
              background: Stack(fit: StackFit.expand, children: [
            Image.network(recipe.thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                    'assets/images/meal_placeholder.png',
                    fit: BoxFit.cover)),
            const DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                  Color(0x33000000),
                  Colors.transparent,
                  Color(0x99000000)
                ],
                        stops: [
                  0,
                  .35,
                  1
                ]))),
          ]))),
      SliverPadding(
          padding: const EdgeInsets.fromLTRB(23, 25, 23, 50),
          sliver: SliverToBoxAdapter(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (recipe.category.isNotEmpty)
                    _InfoChip(
                        icon: Icons.restaurant_menu_rounded,
                        text: recipe.category),
                  if (recipe.area.isNotEmpty)
                    _InfoChip(icon: Icons.public_rounded, text: recipe.area),
                ]),
                const SizedBox(height: 15),
                Text(recipe.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(height: 1.1, letterSpacing: -.7)),
                const SizedBox(height: 10),
                Text('A delicious idea for your next meal.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 15),
                FilledButton.tonalIcon(
                    onPressed: () => context.push('/assistant', extra: recipe),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Ask AI about this recipe')),
                if (isPreview)
                  const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                          'Full details will appear when you’re connected.',
                          style: TextStyle(fontStyle: FontStyle.italic))),
                const SizedBox(height: 27),
                Row(children: [
                  Icon(Icons.shopping_basket_outlined, color: colors.primary),
                  const SizedBox(width: 9),
                  Text('What you’ll need',
                      style: Theme.of(context).textTheme.titleLarge)
                ]),
                const SizedBox(height: 14),
                if (recipe.ingredients.isEmpty)
                  const Text('Ingredient details are unavailable right now.')
                else
                  ...recipe.ingredients.map((ingredient) => Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.circle, size: 7, color: colors.primary),
                            const SizedBox(width: 11),
                            Expanded(
                                child: Text(ingredient,
                                    style:
                                        Theme.of(context).textTheme.bodyLarge)),
                          ]))),
                const SizedBox(height: 22),
                _CookingChecklist(recipeId: recipe.id, steps: instructionSteps),
                if (recipe.tags.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: recipe.tags
                          .map((tag) => Chip(label: Text(tag)))
                          .toList()),
                ],
              ]))),
    ]);
  }
}

class _CookingChecklist extends ConsumerWidget {
  const _CookingChecklist({required this.recipeId, required this.steps});

  final String recipeId;
  final List<String> steps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(cookingProgressProvider(recipeId));
    final completed = progress.valueOrNull ?? const <int>{};
    final allDone = steps.isNotEmpty && completed.length == steps.length;
    final colors = Theme.of(context).colorScheme;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.menu_book_rounded, color: colors.primary),
        const SizedBox(width: 9),
        Expanded(
            child: Text('Let’s make it',
                style: Theme.of(context).textTheme.titleLarge)),
        if (steps.isNotEmpty)
          Text('${completed.length}/${steps.length}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.primary, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 7),
      Text('Tap each step as you go. You’ve got this!',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant)),
      const SizedBox(height: 13),
      if (steps.isEmpty)
        const Text(
            'Cooking instructions are not available for this recipe yet.')
      else ...[
        ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
                value: completed.length / steps.length,
                minHeight: 9,
                backgroundColor: colors.surfaceContainerHighest,
                color: colors.primary)),
        const SizedBox(height: 15),
        if (progress.isLoading)
          const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()))
        else
          ...steps.asMap().entries.map((entry) {
            final isDone = completed.contains(entry.key);
            return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    color: isDone
                        ? colors.secondaryContainer.withValues(alpha: .55)
                        : colors.surface,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                        color: isDone
                            ? colors.primary.withValues(alpha: .25)
                            : colors.outlineVariant),
                  ),
                  child: CheckboxListTile(
                    value: isDone,
                    onChanged: (_) => ref
                        .read(cookingProgressProvider(recipeId).notifier)
                        .toggle(entry.key),
                    controlAffinity: ListTileControlAffinity.leading,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17)),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    secondary: CircleAvatar(
                        radius: 15,
                        backgroundColor: isDone
                            ? colors.primary
                            : colors.surfaceContainerHighest,
                        child: isDone
                            ? const Icon(Icons.check_rounded,
                                size: 18, color: Colors.white)
                            : Text('${entry.key + 1}',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: colors.onSurfaceVariant))),
                    title: Text(entry.value,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.45,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? colors.onSurfaceVariant : null)),
                  ),
                ));
          }),
        AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: allDone
                ? Container(
                    key: const ValueKey('all-done'),
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFE8B8),
                        borderRadius: BorderRadius.circular(19)),
                    child: Row(children: [
                      const Text('🎉', style: TextStyle(fontSize: 27)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text('You did it!',
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 3),
                            const Text('Time to enjoy every bite.'),
                          ])),
                      IconButton(
                          tooltip: 'Start cooking again',
                          onPressed: () => ref
                              .read(cookingProgressProvider(recipeId).notifier)
                              .reset(),
                          icon: const Icon(Icons.replay_rounded)),
                    ]))
                : const SizedBox(key: ValueKey('in-progress'))),
      ],
    ]);
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Chip(
      avatar: Icon(icon, size: 16),
      label: Text(text),
      visualDensity: VisualDensity.compact);
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => SafeArea(
      child: Center(
          child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded)),
                const Icon(Icons.restaurant_outlined, size: 50),
                const SizedBox(height: 14),
                Text('This recipe is taking a break',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try again')),
              ]))));
}
