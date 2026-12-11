import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/storage/memory_secure_store.dart';
import 'package:meal_planner/features/auth/auth_notifier.dart';
import 'package:meal_planner/features/auth/fake_auth_repository.dart';
import 'package:meal_planner/features/auth/login_screen.dart';
import 'package:provider/provider.dart';

Widget app() => ChangeNotifierProvider(
  create: (_) => AuthNotifier(
    FakeAuthRepository(delay: Duration.zero),
    MemorySecureStore(),
    signedIn: false,
  ),
  child: const MaterialApp(home: LoginScreen()),
);

void main() {
  testWidgets('empty fields show errors under them', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.text('Войти'));
    await tester.pump();
    expect(find.text('Введите логин'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);
  });

  testWidgets('wrong password shows the server error', (tester) async {
    await tester.pumpWidget(app());
    await tester.enterText(find.widgetWithText(TextFormField, 'Логин'), 'demo');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Пароль'),
      'wrong',
    );
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Неверный логин или пароль.'), findsOneWidget);
  });
}
