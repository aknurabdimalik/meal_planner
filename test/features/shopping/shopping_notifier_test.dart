import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/shopping/shopping_notifier.dart';
import 'package:meal_planner/features/shopping/shopping_state.dart';

void main() {
  test('load joins the plan with recipes', () async {
    final plans = await FakePlanRepository(delay: Duration.zero).getAll();
    final notifier = ShoppingNotifier(FakeMealRepository(delay: Duration.zero));
    await notifier.load(plans);
    expect(
      notifier.state,
      isA<ShoppingLoaded>().having(
        (s) => s.items.single.name,
        'item',
        'mozzarella balls',
      ),
    );
  });

  test('no connection becomes ShoppingFailed', () async {
    final plans = await FakePlanRepository(delay: Duration.zero).getAll();
    final notifier = ShoppingNotifier(
      FakeMealRepository(
        delay: Duration.zero,
        error: const NoConnectionException(),
      ),
    );
    await notifier.load(plans);
    expect(notifier.state, isA<ShoppingFailed>());
  });
}
