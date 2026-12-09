import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_meal_repository.dart';
import 'features/catalogue/http_meal_repository.dart';
import 'features/catalogue/meal_repository.dart';

import 'core/routes.dart';
import 'features/catalogue/meal.dart';
import 'features/catalogue/meal_detail_screen.dart';

void main() {
  final MealRepository meals = Env.useFakes
      ? FakeMealRepository()
      : HttpMealRepository(ApiClient.real(host: Env.mealsHost));

  runApp(
    ChangeNotifierProvider(
      create: (_) => CatalogueNotifier(meals)..search('chicken'),
      child: const MealPlannerApp(),
    ),
  );
}

class MealPlannerApp extends StatelessWidget {
  const MealPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Planner',
      theme: ThemeData(colorSchemeSeed: Colors.green),
      initialRoute: Routes.catalogue,
      onGenerateRoute: (settings) => switch (settings) {
        RouteSettings(name: Routes.mealDetail, arguments: final Meal meal) =>
          MaterialPageRoute(
            builder: (_) => MealDetailScreen(meal: meal),
            settings: settings,
          ),
        _ => MaterialPageRoute(
          builder: (_) => const CatalogueScreen(),
          settings: settings,
        ),
      },
    );
  }
}
