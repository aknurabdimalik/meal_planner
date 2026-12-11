import '../../core/api/api_exception.dart';
import 'ingredient.dart';
import 'meal.dart';
import 'meal_repository.dart';
import 'meal_search.dart';

class FakeMealRepository implements MealRepository {
  FakeMealRepository({
    this.error,
    this.delay = const Duration(milliseconds: 300),
  });

  ApiException? error;
  int searchCalls = 0;
  final Duration delay;

  static const meals = [
    Meal(
      id: '52777',
      name: 'Mediterranean Pasta Salad',
      category: 'Seafood',
      area: 'Italian',
      ingredients: [Ingredient(name: 'mozzarella balls', measure: '200 g')],
    ),
    Meal(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      category: 'Chicken',
      area: 'Japanese',
      ingredients: [Ingredient(name: 'soy sauce', measure: '3/4 cup')],
    ),
  ];

  @override
  Future<MealSearch> search(String query) async {
    searchCalls++;
    await _wait();
    final text = query.toLowerCase();
    return MealSearch(
      meals.where((meal) => meal.name.toLowerCase().contains(text)).toList(),
    );
  }

  @override
  Future<Meal> getById(String id) async {
    await _wait();
    return meals.firstWhere(
      (meal) => meal.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    final failure = error;
    if (failure != null) throw failure;
  }
}
