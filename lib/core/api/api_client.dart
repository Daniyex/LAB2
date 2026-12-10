import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this.secureStore,
    this.basePath = '',
    this.sendAuth = true,
    this.apiToken,
  });

  final http.Client _client;
  final String host;
  final String basePath;
  final SecureStore secureStore;
  final bool sendAuth;
  final String? apiToken;
  Uri _uri(String path, [Map<String, String>? query]) {
    final joined = '$basePath${path.startsWith('/') ? path : '/$path'}';
    return Uri.https(host, joined, query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = _uri(path, query);
    final watch = Stopwatch()..start();
    try {
      final token =
          apiToken ?? (sendAuth ? await secureStore.readToken() : null);
      final headers = <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request).timeout(
            const Duration(seconds: 10),
          );
      final response = await http.Response.fromStream(streamed);
      watch.stop();
      if (kDebugMode) {
        developer.log(
          '$method ${uri.path} ${response.statusCode} ${watch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
      _check(response.statusCode);
      if (response.statusCode == 204 || response.body.isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } on FormatException {
        throw const BadResponseException();
      }
    } on TimeoutException {
      throw const NoConnectionException('Request timed out');
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(int status) {
    if (status >= 200 && status < 300) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 400 && status < 500) {
      throw const ValidationException();
    }
    if (status >= 500) throw ServerException(status);
  }

  void close() => _client.close();
}
