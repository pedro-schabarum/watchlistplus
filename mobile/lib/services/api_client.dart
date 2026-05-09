import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import 'auth_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  final AuthStorage storage;
  final String baseUrl;
  final http.Client _http;

  ApiClient({
    required this.storage,
    this.baseUrl = AppConstants.apiBaseUrl,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  Future<dynamic> get(String path, {Map<String, String?> query = const {}}) async {
    final uri = _uri(path, query);
    return _send(() async => _http.get(uri, headers: await _headers()));
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final uri = _uri(path);
    return _send(() async => _http.post(uri, headers: await _headers(), body: jsonEncode(body)));
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final uri = _uri(path);
    return _send(() async => _http.put(uri, headers: await _headers(), body: jsonEncode(body)));
  }

  Future<dynamic> patch(String path, [Map<String, dynamic>? body]) async {
    final uri = _uri(path);
    return _send(() async => _http.patch(uri, headers: await _headers(), body: body == null ? null : jsonEncode(body)));
  }

  Future<void> delete(String path) async {
    final uri = _uri(path);
    await _send(() async => _http.delete(uri, headers: await _headers()));
  }

  Uri _uri(String path, [Map<String, String?> query = const {}]) {
    final filtered = Map.fromEntries(query.entries.where((entry) => entry.value != null && entry.value!.isNotEmpty));
    return Uri.parse('$baseUrl$path').replace(queryParameters: filtered.isEmpty ? null : filtered);
  }

  Future<Map<String, String>> _headers() async {
    final token = await storage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final response = await request();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return null;
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw ApiException(_extractMessage(response), statusCode: response.statusCode);
  }

  String _extractMessage(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return decoded['message'] as String? ?? 'Erro ao conectar com o servidor.';
    } catch (_) {
      return 'Erro ao conectar com o servidor.';
    }
  }
}
