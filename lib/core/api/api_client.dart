import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this._store,
    this._onUnauthorized,
  });

  factory ApiClient.real({
    required String host,
    SecureStore? store,
    void Function()? onUnauthorized,
  }) => ApiClient(
    http.Client(),
    host: host,
    store: store,
    onUnauthorized: onUnauthorized,
  );

  final http.Client _client;
  final String host;
  final SecureStore? _store;

  final void Function()? _onUnauthorized;

  static const _timeout = Duration(seconds: 10);

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, Map<String, Object?> body) =>
      _send('POST', path, body: body);

  Future<Object?> put(String path, Map<String, Object?> body) =>
      _send('PUT', path, body: body);

  Future<Object?> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, Uri.https(host, path, query));
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final token = await _store?.readToken();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    final watch = Stopwatch()..start();
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
      if (kDebugMode) {
        log(
          '$method $path ${response.statusCode} ${watch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
      _check(response.statusCode);
      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(int code) {
    if (code >= 200 && code < 300) return;
    if (code == 401) {
      _onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    throw RequestException(code);
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('Response is not valid JSON');
    }
  }
}
