import '../../core/api/json_reader.dart';

class Ingredient {
  const Ingredient({required this.name, required this.measure});

  factory Ingredient.fromJson(Map<String, Object?> json, int number) {
    return Ingredient(
      name: (readField<String?>(json, 'strIngredient$number') ?? '').trim(),
      measure: (readField<String?>(json, 'strMeasure$number') ?? '').trim(),
    );
  }

  final String name;
  final String measure;

  Map<String, Object?> toJson(int number) => {
    'strIngredient$number': name,
    'strMeasure$number': measure,
  };

  Ingredient copyWith({String? name, String? measure}) =>
      Ingredient(name: name ?? this.name, measure: measure ?? this.measure);
}
