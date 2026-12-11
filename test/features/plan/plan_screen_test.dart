import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_notifier.dart';
import 'package:meal_planner/features/plan/plan_screen.dart';
import 'package:provider/provider.dart';

import 'dart:async';

void main() {
  testWidgets('server error shows status and Retry reloads', (tester) async {
    final repo = FakePlanRepository(
      delay: Duration.zero,
      error: const ServerException(503),
    );
    final notifier = PlanNotifier(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: MaterialApp(home: PlanScreen(onOpenCatalogue: () {})),
      ),
    );
    unawaited(notifier.load());
    await tester.pumpAndSettle();
    expect(find.text('Ошибка сервера (503).'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Mediterranean Pasta Salad'), findsOneWidget);
  });
}
