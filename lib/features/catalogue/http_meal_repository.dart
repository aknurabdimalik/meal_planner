import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/storage/json_cache.dart';
import 'meal.dart';
import 'meal_repository.dart';
import 'meal_search.dart';

class HttpMealRepository implements MealRepository {
  HttpMealRepository(this._api, this._cache);

  final ApiClient _api;
  final JsonCache _cache;

  static const _base = '/api/json/v1/1';
  static const _cacheName = 'catalogue';

  @override
  Future<MealSearch> search(String query) async {
    try {
      final json = await _api.get('$_base/search.php', query: {'s': query});
      final meals = _parseMeals(json);
      if (meals.isNotEmpty) {
        await _cache.write(_cacheName, {
          'savedAt': DateTime.now().toIso8601String(),
          'meals': [for (final meal in meals) meal.toJson()],
        });
      }
      return MealSearch(meals);
    } on NoConnectionException {
      final cached = await _readCache();
      if (cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<Meal> getById(String id) async {
    final json = await _api.get('$_base/lookup.php', query: {'i': id});
    final meals = _parseMeals(json);
    if (meals.isEmpty) throw const NotFoundException();
    return meals.first;
  }

  Future<MealSearch?> _readCache() async {
    final json = await _cache.read(_cacheName);
    final savedAt = switch (json) {
      {'savedAt': final String text} => DateTime.tryParse(text),
      _ => null,
    };
    if (json == null || savedAt == null) return null;
    try {
      return MealSearch(_parseMeals(json), cachedAt: savedAt);
    } on BadResponseException {
      return null;
    }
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
