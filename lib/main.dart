import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/file_json_cache.dart';
import 'core/storage/flutter_secure_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_notifier.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/catalogue/fake_meal_repository.dart';
import 'features/catalogue/http_meal_repository.dart';
import 'features/catalogue/meal.dart';
import 'features/catalogue/meal_detail_screen.dart';
import 'features/catalogue/meal_repository.dart';
import 'features/home/home_shell.dart';
import 'features/plan/fake_plan_repository.dart';
import 'features/plan/http_plan_repository.dart';
import 'features/plan/meal_plan.dart';
import 'features/plan/plan_form_screen.dart';
import 'features/plan/plan_notifier.dart';
import 'features/plan/plan_repository.dart';
import 'features/settings/settings_notifier.dart';
import 'features/about/about_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SecureStore store = FlutterSecureStore();
  final signedIn = await store.readToken() != null;
  final settings = SettingsNotifier(await SharedPreferences.getInstance());

  final AuthRepository auth = Env.useFakes
      ? FakeAuthRepository()
      : HttpAuthRepository(ApiClient.real(host: Env.authHost));
  final MealRepository meals = Env.useFakes
      ? FakeMealRepository()
      : HttpMealRepository(
          ApiClient.real(host: Env.mealsHost, store: store),
          FileJsonCache(),
        );
  final PlanRepository plans = Env.useFakes
      ? FakePlanRepository()
      : HttpPlanRepository(ApiClient.real(host: Env.plansHost, store: store));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(auth, store, signedIn: signedIn),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogueNotifier(meals)..search(settings.defaultQuery),
        ),
        ChangeNotifierProvider(create: (_) => PlanNotifier(plans)..load()),
      ],
      child: MealPlannerApp(signedIn: signedIn),
    ),
  );
}

class MealPlannerApp extends StatelessWidget {
  const MealPlannerApp({super.key, required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    // select: приложение перерисовывается только когда меняется тема,
    // а не при смене фото или поиска по умолчанию.
    final dark = context.select<SettingsNotifier, bool>((s) => s.darkMode);
    return MaterialApp(
      title: 'Meal Planner',
      theme: ThemeData(colorSchemeSeed: Colors.green),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: signedIn ? Routes.home : Routes.login,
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
        RouteSettings(name: Routes.login) => MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        ),
        RouteSettings(name: Routes.about) => MaterialPageRoute(
          builder: (_) => const AboutScreen(),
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
