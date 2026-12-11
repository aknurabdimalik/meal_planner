import '../catalogue/meal.dart';
import '../plan/meal_plan.dart';
import 'shopping_item.dart';

abstract final class ShoppingList {
  static List<ShoppingItem> build(
    List<MealPlan> plans,
    Map<String, Meal> mealsById,
  ) {
    final items = <String, ShoppingItem>{};
    for (final plan in plans.where((plan) => !plan.done)) {
      final meal = mealsById[plan.mealId];
      if (meal == null) continue;
      for (final ingredient in meal.ingredients) {
        final key = ingredient.name.toLowerCase();
        final old = items[key];
        items[key] = ShoppingItem(
          name: old?.name ?? ingredient.name,
          measures: [
            ...?old?.measures,
            if (ingredient.measure.isNotEmpty) ingredient.measure,
          ],
          meals: {...?old?.meals, plan.mealName},
        );
      }
    }
    return items.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}
