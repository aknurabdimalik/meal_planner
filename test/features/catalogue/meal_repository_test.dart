import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:meal_planner/features/catalogue/http_meal_repository.dart';

HttpMealRepository repoReturning(String body) => HttpMealRepository(
  ApiClient(
    MockClient((request) async => http.Response(body, 200)),
    host: 'test.com',
  ),
);

void main() {
  group('HttpMealRepository', () {
    test('search parses meals', () async {
      final repo = repoReturning(
        '{"meals": [{"idMeal": "1", "strMeal": "Soup"}]}',
      );
      final meals = await repo.search('soup');
      expect(meals.single.name, 'Soup');
    });

    test('meals: null becomes an empty list', () async {
      final repo = repoReturning('{"meals": null}');
      expect(await repo.search('qwertyzzz'), isEmpty);
    });

    test('wrong type becomes BadResponseException', () async {
      final repo = repoReturning(
        '{"meals": [{"idMeal": 1, "strMeal": "Soup"}]}',
      );
      await expectLater(repo.search('x'), throwsA(isA<BadResponseException>()));
    });

    test('unknown id becomes NotFoundException', () async {
      final repo = repoReturning('{"meals": null}');
      await expectLater(repo.getById('0'), throwsA(isA<NotFoundException>()));
    });
  });

  group('FakeMealRepository', () {
    test('search filters by name', () async {
      final repo = FakeMealRepository(delay: Duration.zero);
      final meals = await repo.search('pasta');
      expect(meals.single.id, '52777');
    });

    test('fails on demand', () async {
      final repo = FakeMealRepository(
        delay: Duration.zero,
        error: const NoConnectionException(),
      );
      await expectLater(
        repo.search('x'),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
