import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';

final recipeServiceProvider = Provider<RecipeService>((ref) => RecipeService());
final searchQueryProvider = StateProvider<String>((ref) => '');
final recipeListProvider = FutureProvider<List<Recipe>>((ref) {
  final service = ref.watch(recipeServiceProvider);
  final query = ref.watch(searchQueryProvider).trim();
  return query.isEmpty ? service.getRandomRecipes() : service.searchRecipes(query);
});
final recipeDetailProvider = FutureProvider.family<Recipe, String>((ref, id) => ref.watch(recipeServiceProvider).getRecipe(id));

final onboardingCompleteProvider = StateProvider<bool>((ref) => false);

class FavoritesNotifier extends StateNotifier<AsyncValue<List<Recipe>>> {
  FavoritesNotifier(this._preferences) : super(const AsyncLoading()) {
    _load();
  }

  static const _key = 'saved_recipes_v1';
  final SharedPreferencesAsync _preferences;

  Future<void> _load() async {
    try {
      final saved = await _preferences.getString(_key);
      if (saved == null || saved.isEmpty) {
        state = const AsyncData([]);
        return;
      }
      final items = (jsonDecode(saved) as List<dynamic>)
          .map((item) => Recipe.fromStorageJson(item as Map<String, dynamic>))
          .toList();
      state = AsyncData(items);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  Future<void> toggle(Recipe recipe) async {
    final current = state.valueOrNull ?? const <Recipe>[];
    final exists = current.any((item) => item.id == recipe.id);
    final updated = exists
        ? current.where((item) => item.id != recipe.id).toList()
        : [...current, recipe];
    state = AsyncData(updated);
    await _preferences.setString(_key, jsonEncode(updated.map((item) => item.toStorageJson()).toList()));
  }

  bool contains(String id) => (state.valueOrNull ?? const <Recipe>[]).any((item) => item.id == id);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, AsyncValue<List<Recipe>>>((ref) {
  return FavoritesNotifier(SharedPreferencesAsync());
});

Future<void> saveOnboardingComplete(WidgetRef ref) async {
  await SharedPreferencesAsync().setBool('onboarding_complete_v1', true);
  ref.read(onboardingCompleteProvider.notifier).state = true;
}

Future<void> loadOnboardingComplete(WidgetRef ref) async {
  ref.read(onboardingCompleteProvider.notifier).state =
      await SharedPreferencesAsync().getBool('onboarding_complete_v1') ?? false;
}
