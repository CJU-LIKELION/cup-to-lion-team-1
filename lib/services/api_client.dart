import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:http/http.dart' as http;

class ApiClient {
  // Android 에뮬레이터는 호스트 PC를 10.0.2.2 로 접근해야 함. 그 외(웹/데스크톱/iOS 시뮬레이터)는 localhost 사용.
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  static Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static Future<dynamic> get(String path) async {
    final res = await http.get(_uri(path)).timeout(const Duration(seconds: 5));
    _check(res);
    return res.body.isEmpty ? null : jsonDecode(res.body);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final res = await http
        .post(_uri(path), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
        .timeout(const Duration(seconds: 5));
    _check(res);
    return res.body.isEmpty ? null : jsonDecode(res.body);
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final res = await http
        .patch(_uri(path), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
        .timeout(const Duration(seconds: 5));
    _check(res);
    return res.body.isEmpty ? null : jsonDecode(res.body);
  }

  static void _check(http.Response res) {
    if (res.statusCode >= 400) {
      throw Exception('API error ${res.statusCode}: ${res.body}');
    }
  }
}
