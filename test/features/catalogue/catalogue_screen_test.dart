import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/catalogue/catalogue_notifier.dart';
import 'package:meal_planner/features/catalogue/catalogue_screen.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:provider/provider.dart';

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
    notifier.search('pasta');
    await tester.pumpAndSettle();
    expect(find.text('Нет интернета. Проверьте подключение.'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Mediterranean Pasta Salad'), findsOneWidget);
  });
}
