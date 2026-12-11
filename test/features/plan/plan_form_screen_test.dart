import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/meal_plan.dart';
import 'package:meal_planner/features/plan/meal_type.dart';
import 'package:meal_planner/features/plan/plan_form_screen.dart';
import 'package:meal_planner/features/plan/plan_notifier.dart';
import 'package:provider/provider.dart';

final draft = MealPlan(
  id: '',
  mealId: '52777',
  mealName: 'Pasta',
  mealThumb: '',
  date: DateTime.utc(2026, 12, 12),
  mealType: MealType.dinner,
  servings: 2,
  done: false,
  notes: '',
);

Widget app() => ChangeNotifierProvider(
  create: (_) => PlanNotifier(FakePlanRepository(delay: Duration.zero)),
  child: MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PlanFormScreen(initial: draft),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  ),
);

Future<void> openForm(WidgetTester tester) async {
  await tester.pumpWidget(app());
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('servings out of range shows an error under the field', (
    tester,
  ) async {
    await openForm(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Порции'), '0');
    await tester.pump();
    expect(find.text('От 1 до 20'), findsOneWidget);
  });

  testWidgets('a dirty form asks before leaving', (tester) async {
    await openForm(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Заметка'),
      'без соли',
    );
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Выйти без сохранения?'), findsOneWidget);
  });

  testWidgets('a clean form leaves without asking', (tester) async {
    await openForm(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Выйти без сохранения?'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
