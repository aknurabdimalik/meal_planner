import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/http_plan_repository.dart';
import 'package:meal_planner/features/plan/meal_plan.dart';
import 'package:meal_planner/features/plan/meal_type.dart';

const planJson =
    '{"id":"1","mealId":"52777","mealName":"Pasta","mealThumb":"",'
    '"date":"2026-12-10T00:00:00.000Z","mealType":"dinner",'
    '"servings":2,"done":false,"notes":""}';

final newPlan = MealPlan(
  id: '',
  mealId: '52777',
  mealName: 'Pasta',
  mealThumb: '',
  date: DateTime.utc(2026, 12, 10),
  mealType: MealType.dinner,
  servings: 2,
  done: false,
  notes: '',
);

http.Request? lastRequest;

HttpPlanRepository repoReturning(String body, {int status = 200}) =>
    HttpPlanRepository(
      ApiClient(
        MockClient((request) async {
          lastRequest = request;
          return http.Response(body, status);
        }),
        host: 'test.com',
      ),
    );

void main() {
  group('HttpPlanRepository', () {
    test('getAll parses a list', () async {
      final plans = await repoReturning('[$planJson]').getAll();
      expect(plans.single.mealType, MealType.dinner);
    });

    test('create sends POST without id and returns the saved plan', () async {
      final response = planJson.replaceFirst('"id":"1"', '"id":"7"');
      final saved = await repoReturning(response, status: 201).create(newPlan);

      expect(lastRequest?.method, 'POST');
      expect(lastRequest?.url.path, '/plans');
      expect(
        lastRequest?.headers['Content-Type'],
        contains('application/json'),
      );
      final body =
          jsonDecode(lastRequest?.body ?? '{}') as Map<String, Object?>;
      expect(body.containsKey('id'), isFalse);
      expect(saved.id, '7');
    });

    test('delete sends DELETE to /plans/1', () async {
      await repoReturning(planJson).delete('1');
      expect(lastRequest?.method, 'DELETE');
      expect(lastRequest?.url.path, '/plans/1');
    });

    test('object instead of list becomes BadResponseException', () async {
      await expectLater(
        repoReturning(planJson).getAll(),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  group('FakePlanRepository', () {
    test('create adds a plan with a new id', () async {
      final repo = FakePlanRepository(delay: Duration.zero);
      final saved = await repo.create(newPlan);
      expect(saved.id, isNotEmpty);
      expect(await repo.getAll(), contains(saved));
    });

    test('deleting an unknown id throws NotFoundException', () async {
      final repo = FakePlanRepository(delay: Duration.zero);
      await expectLater(repo.delete('999'), throwsA(isA<NotFoundException>()));
    });
  });
}
