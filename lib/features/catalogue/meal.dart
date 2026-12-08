import '../../core/api/json_reader.dart';
import 'ingredient.dart';

class Meal {
  const Meal({
    required this.id,
    required this.name,
    this.thumb,
    this.category,
    this.area,
    this.instructions,
    this.source,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, Object?> json) {
    final all = [for (var i = 1; i <= 20; i++) Ingredient.fromJson(json, i)];
    return Meal(
      id: readField<String>(json, 'idMeal'),
      name: readField<String>(json, 'strMeal'),
      thumb: readField<String?>(json, 'strMealThumb'),
      category: readField<String?>(json, 'strCategory'),
      area: readField<String?>(json, 'strArea'),
      instructions: readField<String?>(json, 'strInstructions'),
      source: readField<String?>(json, 'strSource'),
      ingredients: all.where((item) => item.name.isNotEmpty).toList(),
    );
  }

  final String id;
  final String name;
  final String? thumb;
  final String? category;
  final String? area;
  final String? instructions;
  final String? source;
  final List<Ingredient> ingredients;

  Map<String, Object?> toJson() => {
    'idMeal': id,
    'strMeal': name,
    'strMealThumb': thumb,
    'strCategory': category,
    'strArea': area,
    'strInstructions': instructions,
    'strSource': source,
    for (final (index, item) in ingredients.indexed) ...item.toJson(index + 1),
  };

  Meal copyWith({
    String? id,
    String? name,
    String? thumb,
    String? category,
    String? area,
    String? instructions,
    String? source,
    List<Ingredient>? ingredients,
  }) => Meal(
    id: id ?? this.id,
    name: name ?? this.name,
    thumb: thumb ?? this.thumb,
    category: category ?? this.category,
    area: area ?? this.area,
    instructions: instructions ?? this.instructions,
    source: source ?? this.source,
    ingredients: ingredients ?? this.ingredients,
  );
}
