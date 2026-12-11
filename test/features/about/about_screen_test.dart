import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/about/about_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  testWidgets('shows version, build number and mode', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'Meal Planner',
      packageName: 'kz.aknur.meal_planner',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();
    expect(find.text('1.0.0 (1)'), findsOneWidget);
    expect(find.text('debug'), findsOneWidget);
  });
}
