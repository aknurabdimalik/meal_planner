import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/catalogue/meal.dart';

void main() {
  final json = <String, Object?>{
    'idMeal': '52777',
    'strMeal': 'Mediterranean Pasta Salad',
    'strSource': null,
    'strIngredient1': 'mozzarella balls',
    'strMeasure1': '200 g',
    'strIngredient2': '',
    'strMeasure2': '',
    'strIngredient3': null,
    'strMeasure3': null,
  };

  test('fromJson reads a valid meal', () {
    final meal = Meal.fromJson(json);
    expect(meal.id, '52777');
    expect(meal.name, 'Mediterranean Pasta Salad');
    expect(meal.source, isNull);
  });

  test('empty and null ingredients are skipped', () {
    final meal = Meal.fromJson(json);
    expect(meal.ingredients, hasLength(1));
    expect(meal.ingredients.first.name, 'mozzarella balls');
  });

  test('wrong type throws FormatException', () {
    final broken = {...json, 'idMeal': 52777};
    expect(() => Meal.fromJson(broken), throwsFormatException);
  });

  test('toJson and fromJson round-trip', () {
    final meal = Meal.fromJson(json);
    expect(Meal.fromJson(meal.toJson()).toJson(), meal.toJson());
  });
}
