import 'meal.dart';
import 'meal_search.dart';

abstract interface class MealRepository {
  Future<MealSearch> search(String query);
  Future<Meal> getById(String id);
}
