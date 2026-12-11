import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/meal_repository.dart';
import '../plan/meal_plan.dart';
import 'shopping_list.dart';
import 'shopping_state.dart';

class ShoppingNotifier extends ChangeNotifier {
  ShoppingNotifier(this._meals);

  final MealRepository _meals;

  ShoppingState _state = const ShoppingLoading();
  ShoppingState get state => _state;

  final Set<String> _checked = {};
  List<MealPlan> _plans = const [];
  bool _disposed = false;

  bool isChecked(String name) => _checked.contains(name);

  Future<void> load(List<MealPlan> plans) async {
    _plans = plans;
    _state = const ShoppingLoading();
    _notify();
    try {
      final ids = {
        for (final plan in plans)
          if (!plan.done) plan.mealId,
      };
      final meals = await Future.wait([
        for (final id in ids) _meals.getById(id),
      ]);
      _state = ShoppingLoaded(
        ShoppingList.build(plans, {for (final meal in meals) meal.id: meal}),
      );
    } on ApiException catch (error) {
      _state = ShoppingFailed(error);
    }
    _notify();
  }

  Future<void> retry() => load(_plans);

  void toggle(String name) {
    if (!_checked.remove(name)) _checked.add(name);
    _notify();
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
