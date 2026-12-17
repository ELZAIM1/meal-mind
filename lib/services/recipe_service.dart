import 'package:dio/dio.dart';

import '../models/recipe.dart';

class RecipeService {
  RecipeService([Dio? dio]) : _dio = dio ?? Dio(BaseOptions(
          baseUrl: 'https://www.themealdb.com/api/json/v1/1',
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 15),
        ));

  final Dio _dio;

  Future<List<Recipe>> searchRecipes(String query) async {
    final response = await _dio.get<Map<String, dynamic>>('/search.php', queryParameters: {'s': query});
    final meals = response.data?['meals'] as List<dynamic>? ?? [];
    return meals.map((meal) => Recipe.fromJson(meal as Map<String, dynamic>)).toList();
  }

  Future<List<Recipe>> getRandomRecipes() async {
    final recipes = await Future.wait(List.generate(8, (_) => _getRandomRecipe()));
    final unique = <String, Recipe>{for (final recipe in recipes) recipe.id: recipe};
    return unique.values.toList();
  }

  Future<Recipe> _getRandomRecipe() async {
    final response = await _dio.get<Map<String, dynamic>>('/random.php');
    final meals = response.data?['meals'] as List<dynamic>? ?? [];
    if (meals.isEmpty) throw const FormatException('No recipe was returned.');
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<Recipe> getRecipe(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/lookup.php', queryParameters: {'i': id});
    final meals = response.data?['meals'] as List<dynamic>? ?? [];
    if (meals.isEmpty) throw const FormatException('That recipe could not be found.');
    return Recipe.fromJson(meals.first as Map<String, dynamic>);
  }
}
