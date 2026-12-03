import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {this.store, required this.host});

  factory ApiClient.create({SecureStore? store, required String host}) {
    return ApiClient(http.Client(), store: store, host: host);
  }

  final http.Client _client;
  final SecureStore? store;
  final String host;

  static const _timeout = Duration(seconds: 10);

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(String path, {Object? body}) {
    return _send('POST', path, body: body);
  }

  Future<dynamic> put(String path, {Object? body}) {
    return _send('PUT', path, body: body);
  }

  Future<dynamic> delete(String path) {
    return _send('DELETE', path);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.https(host, path, query);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };
    final token = await store?.readToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final watch = Stopwatch()..start();
    http.Response response;
    try {
      response = await _execute(method, uri, headers, body).timeout(_timeout);
    } on SocketException {
      _log(method, path, 'SOCKET_ERROR', watch.elapsedMilliseconds);
      throw const NoConnectionException();
    } on TimeoutException {
      _log(method, path, 'TIMEOUT', watch.elapsedMilliseconds);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(method, path, 'CLIENT_ERROR', watch.elapsedMilliseconds);
      throw const NoConnectionException();
    }

    _log(method, path, '${response.statusCode}', watch.elapsedMilliseconds);
    return _parseResponse(response);
  }

  Future<http.Response> _execute(
    String method,
    Uri uri,
    Map<String, String> headers,
    Object? body,
  ) {
    final encoded = body == null ? null : jsonEncode(body);
    return switch (method) {
      'GET' => _client.get(uri, headers: headers),
      'POST' => _client.post(uri, headers: headers, body: encoded),
      'PUT' => _client.put(uri, headers: headers, body: encoded),
      'DELETE' => _client.delete(uri, headers: headers),
      _ => throw UnsupportedError('Unsupported HTTP method: $method'),
    };
  }

  dynamic _parseResponse(http.Response response) {
    final status = response.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 400 && status < 500) throw ClientErrorException(status);
    if (status >= 500) throw ServerException(status);
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  void _log(String method, String path, String status, int ms) {
    if (kDebugMode) {
      log('$method $path -> $status (${ms}ms)', name: 'api');
    }
  }

  void close() => _client.close();
}
