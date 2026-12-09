enum MealType {
  breakfast('Завтрак'),
  lunch('Обед'),
  dinner('Ужин');

  const MealType(this.label);

  final String label;

  static MealType fromJson(String value) {
    for (final type in values) {
      if (type.name == value) return type;
    }
    throw FormatException('mealType: unknown value "$value"');
  }
}
