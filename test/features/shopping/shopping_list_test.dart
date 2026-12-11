import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/catalogue/ingredient.dart';
import 'package:meal_planner/features/catalogue/meal.dart';
import 'package:meal_planner/features/plan/meal_plan.dart';
import 'package:meal_planner/features/plan/meal_type.dart';
import 'package:meal_planner/features/shopping/shopping_list.dart';

final base = MealPlan(
  id: '1',
  mealId: 'a',
  mealName: 'Soup',
  mealThumb: '',
  date: DateTime.utc(2026, 12, 12),
  mealType: MealType.dinner,
  servings: 2,
  done: false,
  notes: '',
);

const soup = Meal(
  id: 'a',
  name: 'Soup',
  ingredients: [
    Ingredient(name: 'Onion', measure: '1'),
    Ingredient(name: 'Salt', measure: 'pinch'),
  ],
);

const salad = Meal(
  id: 'b',
  name: 'Salad',
  ingredients: [Ingredient(name: 'onion', measure: '2')],
);

void main() {
  test('same ingredient from two meals becomes one line', () {
    final plans = [
      base,
      base.copyWith(id: '2', mealId: 'b', mealName: 'Salad'),
    ];
    final items = ShoppingList.build(plans, {'a': soup, 'b': salad});
    expect(items, hasLength(2));
    final onion = items.first;
    expect(onion.measureText, '1 + 2');
    expect(onion.meals, {'Soup', 'Salad'});
  });

  test('cooked meals are skipped', () {
    final items = ShoppingList.build([base.copyWith(done: true)], {'a': soup});
    expect(items, isEmpty);
  });
}
