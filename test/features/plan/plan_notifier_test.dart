import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/meal_plan.dart';
import 'package:meal_planner/features/plan/plan_notifier.dart';
import 'package:meal_planner/features/plan/plan_state.dart';

List<MealPlan> plansOf(PlanNotifier notifier) => switch (notifier.state) {
  PlanLoaded(:final plans) => plans,
  _ => fail('expected PlanLoaded, got ${notifier.state}'),
};

void main() {
  late FakePlanRepository repo;
  late PlanNotifier notifier;

  setUp(() {
    repo = FakePlanRepository(delay: Duration.zero);
    notifier = PlanNotifier(repo);
  });

  test('load shows plans from the repository', () async {
    await notifier.load();
    expect(plansOf(notifier), hasLength(1));
  });

  test('no connection becomes PlanFailed', () async {
    repo.error = const NoConnectionException();
    await notifier.load();
    expect(notifier.state, isA<PlanFailed>());
  });

  test('toggleDone shows the plan saved by the server', () async {
    await notifier.load();
    await notifier.toggleDone(plansOf(notifier).first);
    expect(plansOf(notifier).first.done, isTrue);
  });

  test('failed delete keeps the plan in the list', () async {
    await notifier.load();
    repo.error = const ServerException(500);
    final error = await notifier.delete('1');
    expect(error, isA<ServerException>());
    expect(plansOf(notifier), hasLength(1));
  });
}
