import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/memory_json_cache.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';
import 'package:meal_planner/features/catalogue/http_meal_repository.dart';

const soup = '{"meals": [{"idMeal": "1", "strMeal": "Soup"}]}';

HttpMealRepository repoReturning(String body) => HttpMealRepository(
  ApiClient(
    MockClient((request) async => http.Response(body, 200)),
    host: 'test.com',
  ),
  MemoryJsonCache(),
);

void main() {
  group('HttpMealRepository', () {
    test('search parses meals', () async {
      final result = await repoReturning(soup).search('soup');
      expect(result.meals.single.name, 'Soup');
      expect(result.isStale, isFalse);
    });

    test('meals: null becomes an empty list', () async {
      final result = await repoReturning('{"meals": null}').search('qwertyzzz');
      expect(result.meals, isEmpty);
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

    test('offline returns the cached list with a flag', () async {
      var online = true;
      final repo = HttpMealRepository(
        ApiClient(
          MockClient((request) async {
            if (!online) throw const SocketException('offline');
            return http.Response(soup, 200);
          }),
          host: 'test.com',
        ),
        MemoryJsonCache(),
      );
      await repo.search('soup');
      online = false;
      final result = await repo.search('soup');
      expect(result.meals.single.name, 'Soup');
      expect(result.isStale, isTrue);
    });

    test('offline without a cache rethrows NoConnectionException', () async {
      final repo = HttpMealRepository(
        ApiClient(
          MockClient((request) async => throw const SocketException('offline')),
          host: 'test.com',
        ),
        MemoryJsonCache(),
      );
      await expectLater(
        repo.search('soup'),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });

  group('FakeMealRepository', () {
    test('search filters by name', () async {
      final repo = FakeMealRepository(delay: Duration.zero);
      final result = await repo.search('pasta');
      expect(result.meals.single.id, '52777');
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
