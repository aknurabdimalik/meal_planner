abstract final class Env {
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const mealsHost = 'www.themealdb.com';
  static const plansHost = String.fromEnvironment(
    'PLANS_HOST',
    defaultValue: '6b182e7e130972d84bdd18be.mockapi.io',
  );
  static const authHost = 'dummyjson.com';
}
