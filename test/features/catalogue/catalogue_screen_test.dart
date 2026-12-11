import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/catalogue/catalogue_notifier.dart';
import 'package:meal_planner/features/catalogue/catalogue_screen.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:provider/provider.dart';

import 'dart:async';

void main() {
  testWidgets('error state shows message and Retry reloads', (tester) async {
    final repo = FakeMealRepository(
      delay: Duration.zero,
      error: const NoConnectionException(),
    );
    final notifier = CatalogueNotifier(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    unawaited(notifier.search('pasta'));
    await tester.pumpAndSettle();
    expect(find.text('Нет интернета. Проверьте подключение.'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Mediterranean Pasta Salad'), findsOneWidget);
  });
  testWidgets('wide screen shows a grid', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final notifier = CatalogueNotifier(
      FakeMealRepository(delay: Duration.zero),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    unawaited(notifier.search(''));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
  });
}
