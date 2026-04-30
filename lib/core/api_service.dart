import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async'; // ضروري للـ TimeoutException
import 'dart:io';    // ضروري للـ SocketException

// ─────────────────────────────────────────────────────────────────────────────
// ⚙️ إعدادات الرابط
// "http://10.0.2.2", emulator
//  "http://192.168.1.13"    shahd
//    192.168.1.26        mohammad
//  'https://salameh-apk-production-b807.up.railway.app'
// ─────────────────────────────────────────────────────────────────────────────
const String _baseUrl = 'https://salameh-apk-production-b807.up.railway.app';

class ApiService {
  // ── Singleton ──────────────────────────────────────────────────────────────
  ApiService._();
  static final ApiService instance = ApiService._();

  // ── Token helpers ──────────────────────────────────────────────────────────
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await _getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  Future<Map<String, dynamic>> _safeRequest(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(const Duration(seconds: 90));
      return _parse(res);
    } on SocketException {
      throw const ApiException(
        message: 'There is no internet connection. Please check your network.',
        statusCode: 0,
      );
    } on TimeoutException {
      throw const ApiException(
        message: 'The connection to the server has timed out. Please try again.',
        statusCode: 408,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: ${e.toString()}', statusCode: 500);
    }
  }


  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    return _safeRequest(() async => await http.post(
      Uri.parse('$_baseUrl$path'),
      headers: await _headers(),
      body: jsonEncode(body),
    ));
  }

  Future<Map<String, dynamic>> postAuth(String path, Map<String, dynamic> body) async {
    return _safeRequest(() async => await http.post(
      Uri.parse('$_baseUrl$path'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    ));
  }

  Future<Map<String, dynamic>> get(String path) async {
    return _safeRequest(() async => await http.get(
      Uri.parse('$_baseUrl$path'),
      headers: await _headers(auth: true),
    ));
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    return _safeRequest(() async => await http.put(
      Uri.parse('$_baseUrl$path'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    ));
  }

  Future<Map<String, dynamic>> delete(String path, {Map<String, dynamic>? body}) async {
    return _safeRequest(() async {
      final req = http.Request('DELETE', Uri.parse('$_baseUrl$path'));
      req.headers.addAll(await _headers(auth: true));
      if (body != null) req.body = jsonEncode(body);
      final streamed = await req.send();
      return await http.Response.fromStream(streamed);
    });
  }

  Map<String, dynamic> _parse(http.Response res) {
    dynamic body;
    
    try {
      body = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (e) {
      throw ApiException(
        message: 'Invalid response from the server(${res.statusCode})',
        statusCode: res.statusCode,
      );
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body as Map<String, dynamic>;
    }

    if (res.statusCode == 401) {
      throw const ApiException(message: 'The session has ended, please log in again.', statusCode: 401);
    }
    
    if (res.statusCode == 429) {
      throw ApiException(
        message: body['detail'] ?? 'Too many requests, please wait a little.',
        statusCode: 429,
      );
    }

    final detail = body['detail'];
    final message = detail is String
        ? detail
        : (detail is List ? detail.first['msg'] : 'An unknown error occurred');

    throw ApiException(message: message, statusCode: res.statusCode);
  }


  String getOptimizedImageUrl(String? url, {int width = 250}) {
  if (url == null || url.isEmpty) return '';
  if (!url.contains('cloudinary.com')) return url;

  return url.replaceFirst('/upload/', '/upload/w_$width,c_fill,q_auto,f_auto/');
}

}

// ─────────────────────────────────────────────────────────────────────────────
// Exception 
// ─────────────────────────────────────────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException({required this.message, required this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}