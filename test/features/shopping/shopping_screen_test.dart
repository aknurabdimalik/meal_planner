import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_notifier.dart';
import 'package:meal_planner/features/shopping/shopping_notifier.dart';
import 'package:meal_planner/features/shopping/shopping_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('empty plan shows an empty list with an action', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                PlanNotifier(FakePlanRepository(delay: Duration.zero)),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                ShoppingNotifier(FakeMealRepository(delay: Duration.zero)),
          ),
        ],
        child: const MaterialApp(home: ShoppingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Покупать нечего: в плане нет неприготовленных блюд.'),
      findsOneWidget,
    );
    expect(find.text('К плану'), findsOneWidget);
  });
}
