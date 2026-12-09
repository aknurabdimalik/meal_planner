import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meal_repository.dart';

class HttpMealRepository implements MealRepository {
  HttpMealRepository(this._api);

  final ApiClient _api;

  static const _base = '/api/json/v1/1';

  @override
  Future<List<Meal>> search(String query) async {
    final json = await _api.get('$_base/search.php', query: {'s': query});
    return _parseMeals(json);
  }

  @override
  Future<Meal> getById(String id) async {
    final json = await _api.get('$_base/lookup.php', query: {'i': id});
    final meals = _parseMeals(json);
    if (meals.isEmpty) throw const NotFoundException();
    return meals.first;
  }

  List<Meal> _parseMeals(Object? json) {
    final list = switch (json) {
      {'meals': null} => const <Object?>[],
      {'meals': final List<Object?> items} => items,
      _ => throw const BadResponseException('meal: no "meals" list'),
    };
    try {
      return [
        for (final item in list)
          if (item is Map<String, Object?>)
            Meal.fromJson(item)
          else
            throw const BadResponseException('meal: item is not an object'),
      ];
    } on FormatException catch (error) {
      throw BadResponseException('meal: ${error.message}');
    }
  }
}
