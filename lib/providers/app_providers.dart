import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';

final recipeServiceProvider = Provider<RecipeService>((ref) => RecipeService());
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
final selectedAreaProvider = StateProvider<String?>((ref) => null);
final categoryListProvider = FutureProvider<List<String>>(
    (ref) => ref.watch(recipeServiceProvider).getCategories());
final areaListProvider = FutureProvider<List<String>>(
    (ref) => ref.watch(recipeServiceProvider).getAreas());
final recipeListProvider = FutureProvider<List<Recipe>>((ref) {
  final service = ref.watch(recipeServiceProvider);
  final query = ref.watch(searchQueryProvider).trim();
  final category = ref.watch(selectedCategoryProvider);
  final area = ref.watch(selectedAreaProvider);
  if (query.isNotEmpty) return service.searchRecipes(query);
  if (category != null) return service.getRecipesByCategory(category);
  if (area != null) return service.getRecipesByArea(area);
  return service.getRandomRecipes();
});
final recipeDetailProvider = FutureProvider.family<Recipe, String>(
    (ref, id) => ref.watch(recipeServiceProvider).getRecipe(id));

final onboardingCompleteProvider = StateProvider<bool>((ref) => false);
final userNameProvider = StateProvider<String>((ref) => '');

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
    await _preferences.setString(
        _key, jsonEncode(updated.map((item) => item.toStorageJson()).toList()));
  }

  bool contains(String id) =>
      (state.valueOrNull ?? const <Recipe>[]).any((item) => item.id == id);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<Recipe>>>((ref) {
  return FavoritesNotifier(SharedPreferencesAsync());
});

class CookingProgressNotifier extends StateNotifier<AsyncValue<Set<int>>> {
  CookingProgressNotifier(this._preferences, this.recipeId)
      : super(const AsyncLoading()) {
    _load();
  }

  static const _key = 'cooking_progress_v1';
  final SharedPreferencesAsync _preferences;
  final String recipeId;
  Map<String, dynamic> _allProgress = {};

  Future<void> _load() async {
    try {
      final saved = await _preferences.getString(_key);
      if (saved != null && saved.isNotEmpty) {
        _allProgress = jsonDecode(saved) as Map<String, dynamic>;
      }
      final completed = (_allProgress[recipeId] as List<dynamic>? ?? [])
          .map((step) => step as int)
          .toSet();
      state = AsyncData(completed);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  Future<void> toggle(int step) async {
    final completed = {...(state.valueOrNull ?? const <int>{})};
    if (!completed.add(step)) completed.remove(step);
    state = AsyncData(completed);
    _allProgress[recipeId] = completed.toList()..sort();
    await _preferences.setString(_key, jsonEncode(_allProgress));
  }

  Future<void> reset() async {
    _allProgress.remove(recipeId);
    state = const AsyncData<Set<int>>({});
    if (_allProgress.isEmpty) {
      await _preferences.remove(_key);
    } else {
      await _preferences.setString(_key, jsonEncode(_allProgress));
    }
  }
}

final cookingProgressProvider = StateNotifierProvider.family<
    CookingProgressNotifier, AsyncValue<Set<int>>, String>((ref, recipeId) {
  return CookingProgressNotifier(SharedPreferencesAsync(), recipeId);
});

Future<void> saveOnboardingComplete(WidgetRef ref, String name) async {
  final preferences = SharedPreferencesAsync();
  await preferences.setString('user_name_v1', name.trim());
  await preferences.setBool('onboarding_complete_v1', true);
  ref.read(userNameProvider.notifier).state = name.trim();
  ref.read(onboardingCompleteProvider.notifier).state = true;
}

Future<void> updateUserName(WidgetRef ref, String name) async {
  final trimmedName = name.trim();
  await SharedPreferencesAsync().setString('user_name_v1', trimmedName);
  ref.read(userNameProvider.notifier).state = trimmedName;
}

Future<void> loadOnboardingComplete(WidgetRef ref) async {
  final preferences = SharedPreferencesAsync();
  ref.read(userNameProvider.notifier).state =
      await preferences.getString('user_name_v1') ?? '';
  ref.read(onboardingCompleteProvider.notifier).state =
      await preferences.getBool('onboarding_complete_v1') ?? false;
}
