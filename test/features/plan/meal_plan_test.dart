import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/plan/meal_plan.dart';
import 'package:meal_planner/features/plan/meal_type.dart';

void main() {
  final json = <String, Object?>{
    'id': '1',
    'mealId': '52777',
    'mealName': 'Mediterranean Pasta Salad',
    'mealThumb': '',
    'date': '2026-12-10T00:00:00.000Z',
    'mealType': 'dinner',
    'servings': 2,
    'done': false,
    'notes': 'Без оливок',
  };

  test('fromJson reads a valid plan', () {
    final plan = MealPlan.fromJson(json);
    expect(plan.mealType, MealType.dinner);
    expect(plan.servings, 2);
    expect(plan.date.day, 10);
  });

  test('servings as 2.0 is read as int', () {
    final plan = MealPlan.fromJson({...json, 'servings': 2.0});
    expect(plan.servings, 2);
  });

  test('wrong type throws FormatException', () {
    expect(
      () => MealPlan.fromJson({...json, 'done': 'no'}),
      throwsFormatException,
    );
  });

  test('unknown mealType throws FormatException', () {
    expect(
      () => MealPlan.fromJson({...json, 'mealType': 'snack'}),
      throwsFormatException,
    );
  });

  test('toJson and fromJson round-trip', () {
    final plan = MealPlan.fromJson(json);
    expect(MealPlan.fromJson(plan.toJson()).toJson(), plan.toJson());
  });

  test('isMissed is true only for past days that are not done', () {
    final plan = MealPlan.fromJson(json);
    expect(plan.isMissed(DateTime(2026, 12, 11)), isTrue);
    expect(plan.isMissed(DateTime(2026, 12, 10)), isFalse);
    expect(plan.copyWith(done: true).isMissed(DateTime(2026, 12, 11)), isFalse);
  });
}
