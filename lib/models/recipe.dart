class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
    this.tags = const [],
    this.youtubeUrl = '',
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final List<String> tags;
  final String youtubeUrl;

  factory Recipe.fromJson(Map<String, dynamic> json,
      {String fallbackCategory = '', String fallbackArea = ''}) {
    final ingredients = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = (json['strIngredient$i'] as String? ?? '').trim();
      final measure = (json['strMeasure$i'] as String? ?? '').trim();
      if (ingredient.isNotEmpty) {
        ingredients.add(measure.isEmpty ? ingredient : '$measure $ingredient');
      }
    }
    final rawTags = (json['strTags'] as String? ?? '').trim();
    return Recipe(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? 'Untitled recipe',
      thumbnailUrl: json['strMealThumb'] as String? ?? '',
      category: json['strCategory'] as String? ?? fallbackCategory,
      area: json['strArea'] as String? ?? fallbackArea,
      instructions: json['strInstructions'] as String? ?? '',
      ingredients: ingredients,
      tags: rawTags.isEmpty
          ? const []
          : rawTags.split(',').map((tag) => tag.trim()).toList(),
      youtubeUrl: json['strYoutube'] as String? ?? '',
    );
  }

  factory Recipe.fromStorageJson(Map<String, dynamic> json) => Recipe(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Untitled recipe',
        thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
        category: json['category'] as String? ?? '',
        area: json['area'] as String? ?? '',
      );

  Map<String, dynamic> toStorageJson() => {
        'id': id,
        'name': name,
        'thumbnailUrl': thumbnailUrl,
        'category': category,
        'area': area,
      };
}
