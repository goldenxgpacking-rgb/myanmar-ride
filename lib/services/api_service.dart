import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // 后端地址 - 根据运行环境调整
  // 真机连电脑同一 WiFi：用电脑 IP
  // Android 模拟器连宿主机：http://10.0.2.2:5000
  static String baseUrl = 'http://192.168.1.3:5000';

  // 如需动态修改 IP（设置页面配置）
  static void setBaseUrl(String url) {
    baseUrl = url;
  }

  // HTTP 客户端
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final url = '$baseUrl$endpoint';
    debugPrint('API POST: $url, body: $body');

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      debugPrint('API Response [${response.statusCode}]: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      debugPrint('API Error: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> get(
    String endpoint,
  ) async {
    final url = '$baseUrl$endpoint';
    debugPrint('API GET: $url');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      debugPrint('API Response [${response.statusCode}]: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      debugPrint('API Error: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}
