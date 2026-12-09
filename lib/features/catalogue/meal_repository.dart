import 'meal.dart';

abstract interface class MealRepository {
  Future<List<Meal>> search(String query);
  Future<Meal> getById(String id);
}
