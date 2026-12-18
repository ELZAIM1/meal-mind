import 'package:flutter/material.dart';

import '../models/recipe.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard(
      {super.key, required this.recipe, required this.onTap, this.trailing});

  final Recipe recipe;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              Image.network(recipe.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.asset(
                      'assets/images/meal_placeholder.png',
                      fit: BoxFit.cover)),
              if (trailing != null)
                Positioned(top: 10, right: 10, child: trailing!),
              Positioned(
                  left: 11,
                  bottom: 11,
                  child: _Tag(
                      text: recipe.category.isEmpty
                          ? 'RECIPE'
                          : recipe.category.toUpperCase())),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(recipe.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(recipe.area.isEmpty ? 'A recipe to try' : recipe.area,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .92),
            borderRadius: BorderRadius.circular(100)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(text,
                style: const TextStyle(
                    fontSize: 9,
                    letterSpacing: .9,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF35513A)))),
      );
}
