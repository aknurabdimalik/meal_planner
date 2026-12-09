import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'meal_plan.dart';
import 'plan_repository.dart';

class HttpPlanRepository implements PlanRepository {
  HttpPlanRepository(this._api);

  final ApiClient _api;

  static const _path = '/plans';

  @override
  Future<List<MealPlan>> getAll() async {
    final json = await _api.get(_path);
    if (json is! List<Object?>) {
      throw const BadResponseException('plans: expected a list');
    }
    return [for (final item in json) _parse(item)];
  }

  @override
  Future<MealPlan> getById(String id) async {
    return _parse(await _api.get('$_path/$id'));
  }

  @override
  Future<MealPlan> create(MealPlan plan) async {
    final body = plan.toJson()..remove('id');
    return _parse(await _api.post(_path, body));
  }

  @override
  Future<MealPlan> update(MealPlan plan) async {
    return _parse(await _api.put('$_path/${plan.id}', plan.toJson()));
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }

  MealPlan _parse(Object? item) {
    if (item is! Map<String, Object?>) {
      throw const BadResponseException('plan: item is not an object');
    }
    try {
      return MealPlan.fromJson(item);
    } on FormatException catch (error) {
      throw BadResponseException('plan: ${error.message}');
    }
  }
}
