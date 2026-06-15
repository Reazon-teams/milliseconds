import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env.dart';

/// 백엔드 응답 표준 봉투: { ok: bool, data: ..., error: ... }
class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => 'ApiException: $message';
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _base = baseUrl ?? Env.apiBaseUrl;

  final http.Client _client;
  final String _base;

  Uri _uri(String path, [Map<String, dynamic>? q]) {
    final query = q?.map((k, v) => MapEntry(k, '$v'));
    return Uri.parse('$_base$path').replace(queryParameters: query);
  }

  Future<dynamic> getJson(String path, {Map<String, dynamic>? query}) async {
    final res = await _client
        .get(_uri(path, query), headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));
    return _decode(res);
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    final res = await _client
        .post(
          _uri(path),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    return _decode(res);
  }

  dynamic _decode(http.Response res) {
    Map<String, dynamic> json;
    try {
      json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('서버 응답을 해석할 수 없습니다 (${res.statusCode})');
    }
    if (json['ok'] == true) return json['data'];
    throw ApiException(json['error']?.toString() ?? '요청 실패 (${res.statusCode})');
  }

  void close() => _client.close();
}
