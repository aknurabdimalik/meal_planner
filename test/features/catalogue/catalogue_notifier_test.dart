import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/catalogue/catalogue_notifier.dart';
import 'package:meal_planner/features/catalogue/catalogue_state.dart';
import 'package:meal_planner/features/catalogue/fake_meal_repository.dart';

void main() {
  test('search loads meals', () async {
    final notifier = CatalogueNotifier(
      FakeMealRepository(delay: Duration.zero),
    );
    await notifier.search('pasta');
    expect(
      notifier.state,
      isA<CatalogueLoaded>().having((s) => s.meals.length, 'meals', 1),
    );
  });

  test('no connection becomes CatalogueFailed', () async {
    final repo = FakeMealRepository(
      delay: Duration.zero,
      error: const NoConnectionException(),
    );
    final notifier = CatalogueNotifier(repo);
    await notifier.search('pasta');
    expect(
      notifier.state,
      isA<CatalogueFailed>().having(
        (s) => s.error,
        'error',
        isA<NoConnectionException>(),
      ),
    );
  });
  test('typing fast sends only one search', () async {
    final repo = FakeMealRepository(delay: Duration.zero);
    final notifier = CatalogueNotifier(repo);
    notifier.searchAsYouType('p');
    notifier.searchAsYouType('pa');
    notifier.searchAsYouType('pasta');
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(repo.searchCalls, 1);
    expect(notifier.query, 'pasta');
  });
}
