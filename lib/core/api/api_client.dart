import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host});

  factory ApiClient.real({required String host}) =>
      ApiClient(http.Client(), host: host);

  final http.Client _client;
  final String host;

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
    if (code == 401) throw const UnauthorizedException();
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
