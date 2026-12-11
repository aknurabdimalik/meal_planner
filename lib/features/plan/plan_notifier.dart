import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'meal_plan.dart';
import 'plan_repository.dart';
import 'plan_state.dart';

class PlanNotifier extends ChangeNotifier {
  PlanNotifier(this._repository);

  final PlanRepository _repository;

  PlanState _state = const PlanLoading();
  PlanState get state => _state;
  int get pendingCount => switch (_state) {
    PlanLoaded(:final plans) => plans.where((plan) => !plan.done).length,
    _ => 0,
  };

  bool _disposed = false;

  Future<void> load() async {
    _state = const PlanLoading();
    _notify();
    try {
      _state = PlanLoaded(await _repository.getAll());
    } on ApiException catch (error) {
      _state = PlanFailed(error);
    }
    _notify();
  }

  Future<ApiException?> toggleDone(MealPlan plan) async {
    try {
      final saved = await _repository.update(plan.copyWith(done: !plan.done));
      _replaceList(
        (plans) => [
          for (final item in plans) item.id == saved.id ? saved : item,
        ],
      );
      return null;
    } on ApiException catch (error) {
      return error;
    }
  }

  Future<ApiException?> delete(String id) async {
    try {
      await _repository.delete(id);
      _replaceList((plans) => plans.where((item) => item.id != id).toList());
      return null;
    } on ApiException catch (error) {
      return error;
    }
  }

  Future<({MealPlan? saved, ApiException? error})> save(MealPlan plan) async {
    try {
      final isNew = plan.id.isEmpty;
      final saved = isNew
          ? await _repository.create(plan)
          : await _repository.update(plan);
      _replaceList(
        (plans) => isNew
            ? [...plans, saved]
            : [for (final item in plans) item.id == saved.id ? saved : item],
      );
      return (saved: saved, error: null);
    } on ApiException catch (error) {
      return (saved: null, error: error);
    }
  }

  void _replaceList(List<MealPlan> Function(List<MealPlan>) change) {
    final current = _state;
    if (current is PlanLoaded) {
      _state = PlanLoaded(change(current.plans));
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
