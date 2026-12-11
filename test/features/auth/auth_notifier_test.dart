import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/memory_secure_store.dart';
import 'package:meal_planner/features/auth/auth_notifier.dart';
import 'package:meal_planner/features/auth/fake_auth_repository.dart';

void main() {
  late MemorySecureStore store;
  late AuthNotifier notifier;

  setUp(() {
    store = MemorySecureStore();
    notifier = AuthNotifier(
      FakeAuthRepository(delay: Duration.zero),
      store,
      signedIn: false,
    );
  });

  test('correct login stores the token', () async {
    final error = await notifier.signIn('demo', 'demo1234');
    expect(error, isNull);
    expect(notifier.signedIn, isTrue);
    expect(await store.readToken(), 'fake-token');
  });

  test('wrong password stores nothing', () async {
    final error = await notifier.signIn('demo', 'wrong');
    expect(error, isA<UnauthorizedException>());
    expect(await store.readToken(), isNull);
  });

  test('sign out deletes the token', () async {
    await notifier.signIn('demo', 'demo1234');
    await notifier.signOut();
    expect(notifier.signedIn, isFalse);
    expect(await store.readToken(), isNull);
  });
  test('expire signs out and deletes the token', () async {
    await notifier.signIn('demo', 'demo1234');
    await notifier.expire();
    expect(notifier.signedIn, isFalse);
    expect(await store.readToken(), isNull);
  });
}
