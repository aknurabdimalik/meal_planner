import 'meal_plan.dart';

abstract interface class PlanRepository {
  Future<List<MealPlan>> getAll();
  Future<MealPlan> getById(String id);
  Future<MealPlan> create(MealPlan plan);
  Future<MealPlan> update(MealPlan plan);
  Future<void> delete(String id);
}
