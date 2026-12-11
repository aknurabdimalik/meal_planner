import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/plan/meal_plan.dart';
import 'features/plan/plan_form_screen.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/catalogue/fake_meal_repository.dart';
import 'features/catalogue/http_meal_repository.dart';
import 'features/catalogue/meal.dart';
import 'features/catalogue/meal_detail_screen.dart';
import 'features/catalogue/meal_repository.dart';
import 'features/home/home_shell.dart';
import 'features/plan/fake_plan_repository.dart';
import 'features/plan/http_plan_repository.dart';
import 'features/plan/plan_notifier.dart';
import 'features/plan/plan_repository.dart';

void main() {
  final MealRepository meals = Env.useFakes
      ? FakeMealRepository()
      : HttpMealRepository(ApiClient.real(host: Env.mealsHost));
  final PlanRepository plans = Env.useFakes
      ? FakePlanRepository()
      : HttpPlanRepository(ApiClient.real(host: Env.plansHost));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(meals)..search('chicken'),
        ),
        ChangeNotifierProvider(create: (_) => PlanNotifier(plans)..load()),
      ],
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
      initialRoute: Routes.home,
      onGenerateRoute: (settings) => switch (settings) {
        RouteSettings(name: Routes.mealDetail, arguments: final Meal meal) =>
          MaterialPageRoute(
            builder: (_) => MealDetailScreen(meal: meal),
            settings: settings,
          ),
        RouteSettings(name: Routes.planForm, arguments: final MealPlan plan) =>
          MaterialPageRoute<MealPlan>(
            builder: (_) => PlanFormScreen(initial: plan),
            settings: settings,
          ),
        _ => MaterialPageRoute(
          builder: (_) => const HomeShell(),
          settings: settings,
        ),
      },
    );
  }
}
