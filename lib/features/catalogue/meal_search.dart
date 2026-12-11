import 'meal.dart';

class MealSearch {
  const MealSearch(this.meals, {this.cachedAt});

  final List<Meal> meals;

  final DateTime? cachedAt;

  bool get isStale => cachedAt != null;
}
