import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/memory_secure_store.dart';

ApiClient clientReturning(int code, String body) => ApiClient(
  MockClient((request) async => http.Response(body, code)),
  host: 'test.com',
);

void main() {
  test('200 returns decoded JSON', () async {
    final api = clientReturning(200, '{"meals": null}');
    expect(await api.get('/search'), {'meals': null});
  });

  test('404 becomes NotFoundException', () async {
    final api = clientReturning(404, '');
    await expectLater(api.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException', () async {
    final api = clientReturning(500, '');
    await expectLater(api.get('/x'), throwsA(isA<ServerException>()));
  });

  test('no internet becomes NoConnectionException', () async {
    final api = ApiClient(
      MockClient((request) async => throw const SocketException('offline')),
      host: 'test.com',
    );
    await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('adds Bearer token from the store', () async {
    http.Request? sent;
    final api = ApiClient(
      MockClient((request) async {
        sent = request;
        return http.Response('{}', 200);
      }),
      host: 'test.com',
      store: MemorySecureStore('abc'),
    );
    await api.get('/x');
    expect(sent?.headers['Authorization'], 'Bearer abc');
  });

  test('sends no Authorization without a token', () async {
    http.Request? sent;
    final api = ApiClient(
      MockClient((request) async {
        sent = request;
        return http.Response('{}', 200);
      }),
      host: 'test.com',
      store: MemorySecureStore(),
    );
    await api.get('/x');
    expect(sent?.headers.containsKey('Authorization'), isFalse);
  });
  test('401 calls onUnauthorized and throws', () async {
    var called = false;
    final api = ApiClient(
      MockClient((request) async => http.Response('', 401)),
      host: 'test.com',
      onUnauthorized: () => called = true,
    );
    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(called, isTrue);
  });
}
