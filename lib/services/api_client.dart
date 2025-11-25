import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skillpath/services/token_storage.dart';
import 'package:skillpath/utils/app_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient._internal();
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient.instance() => _instance;

  final TokenStorage _tokenStorage = TokenStorage();
  final http.Client _client = http.Client();

  String? _token;

  Future<void> init() async {
    _token = await _tokenStorage.readToken();
  }

  Future<void> setToken(String token) async {
    _token = token;
    await _tokenStorage.saveToken(token);
  }

  Future<void> clearToken() async {
    _token = null;
    await _tokenStorage.clearToken();
  }

  Uri _buildUri(String path, Map<String, dynamic>? query) {
    final trimmedPath = path.startsWith('/') ? path : '/$path';
    final base = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base$trimmedPath');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query.map((key, value) => MapEntry(key, '$value')));
  }

  Map<String, String> _defaultHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return _request('GET', path, queryParameters: queryParameters);
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    return _request('POST', path, body: body);
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    return _request('PUT', path, body: body);
  }

  Future<dynamic> delete(String path, {Map<String, dynamic>? body}) async {
    return _request('DELETE', path, body: body);
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = _defaultHeaders();

    http.Response response;
    final encodedBody = body != null ? json.encode(body) : null;

    switch (method) {
      case 'GET':
        response = await _client.get(uri, headers: headers);
        break;
      case 'POST':
        response = await _client.post(uri, headers: headers, body: encodedBody);
        break;
      case 'PUT':
        response = await _client.put(uri, headers: headers, body: encodedBody);
        break;
      case 'DELETE':
        response = await _client.delete(uri, headers: headers, body: encodedBody);
        break;
      default:
        throw ArgumentError('Unsupported HTTP method: $method');
    }

    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final text = response.body;
    final hasBody = text.isNotEmpty;
    final decoded = hasBody ? json.decode(text) : {};

    if (response.statusCode >= 400) {
      final message = decoded is Map<String, dynamic> && decoded['message'] != null
          ? decoded['message'] as String
          : text;
      throw ApiException(response.statusCode, message.toString());
    }

    return decoded;
  }
}
