import '../../core/api/api_exception.dart';
import 'meal_plan.dart';
import 'meal_type.dart';
import 'plan_repository.dart';

class FakePlanRepository implements PlanRepository {
  FakePlanRepository({
    this.error,
    this.delay = const Duration(milliseconds: 300),
  });

  ApiException? error;
  final Duration delay;

  final List<MealPlan> _plans = [
    MealPlan(
      id: '1',
      mealId: '52777',
      mealName: 'Mediterranean Pasta Salad',
      mealThumb: '',
      date: DateTime.utc(2026, 12, 10),
      mealType: MealType.dinner,
      servings: 2,
      done: false,
      notes: 'Без оливок',
    ),
  ];
  int _nextId = 2;

  @override
  Future<List<MealPlan>> getAll() async {
    await _wait();
    return List.unmodifiable(_plans);
  }

  @override
  Future<MealPlan> getById(String id) async {
    await _wait();
    return _plans.firstWhere(
      (plan) => plan.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<MealPlan> create(MealPlan plan) async {
    await _wait();
    final saved = plan.copyWith(id: '${_nextId++}');
    _plans.add(saved);
    return saved;
  }

  @override
  Future<MealPlan> update(MealPlan plan) async {
    await _wait();
    final index = _plans.indexWhere((item) => item.id == plan.id);
    if (index == -1) throw const NotFoundException();
    _plans[index] = plan;
    return plan;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _plans.length;
    _plans.removeWhere((plan) => plan.id == id);
    if (_plans.length == before) throw const NotFoundException();
  }

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    final failure = error;
    if (failure != null) throw failure;
  }
}
