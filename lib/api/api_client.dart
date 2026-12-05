import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kids_mart/api/api_config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.response});
  final String message;
  final int? statusCode;
  final Object? response;
  @override
  String toString() => message;
}

class ApiClient {
  const ApiClient({this.client});
  final http.Client? client;

  Future<Object?> get(String path, {Map<String, Object?> queryParameters = const {}, String? accessToken}) =>
      _request('GET', path, queryParameters: queryParameters, accessToken: accessToken);
  Future<Object?> post(String path, {Object? body, String? accessToken}) =>
      _request('POST', path, body: body, accessToken: accessToken);
  Future<Object?> patch(String path, {Object? body, String? accessToken}) =>
      _request('PATCH', path, body: body, accessToken: accessToken);
  Future<Object?> delete(String path, {String? accessToken}) =>
      _request('DELETE', path, accessToken: accessToken);

  Future<Object?> _request(String method, String path, {Object? body, Map<String, Object?> queryParameters = const {}, String? accessToken}) async {
    final uri = Uri.parse(ApiConfig.shopBaseUrl).resolve(path).replace(
      queryParameters: queryParameters.isEmpty ? null : {
        for (final entry in queryParameters.entries) if (entry.value != null) entry.key: '${entry.value}',
      },
    );
    final headers = <String, String>{'Accept': 'application/json', if (body != null) 'Content-Type': 'application/json', if (accessToken != null && accessToken.isNotEmpty) 'Authorization': 'Bearer $accessToken'};
    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);
    final response = await (client ?? http.Client()).send(request);
    final text = await response.stream.bytesToString();
    Object? decoded;
    try { decoded = text.isEmpty ? null : jsonDecode(text); } catch (_) { decoded = text; }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map ? (decoded['message'] ?? decoded['error'] ?? 'Request failed').toString() : 'Request failed';
      throw ApiException(message, statusCode: response.statusCode, response: decoded);
    }
    return decoded;
  }
}
