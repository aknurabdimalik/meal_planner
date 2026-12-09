import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:meal_planner/features/catalogue/meal_detail_screen.dart';

void main() {
  final meal = FakeMealRepository.meals.first;

  testWidgets('shows ingredients and hides source without a link', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: MealDetailScreen(meal: meal)));
    expect(find.text('mozzarella balls'), findsOneWidget);
    expect(find.text('200 g'), findsOneWidget);
    expect(find.text('Открыть источник'), findsNothing);
  });

  testWidgets('shows source button when the meal has a link', (tester) async {
    final withLink = meal.copyWith(source: 'https://example.com');
    await tester.pumpWidget(
      MaterialApp(home: MealDetailScreen(meal: withLink)),
    );
    expect(find.text('Открыть источник'), findsOneWidget);
  });
}
