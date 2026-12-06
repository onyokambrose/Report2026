import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Database {
  Database._();
  static final Database instance = Database._();

  static const String baseUrl = 'https://report2026.onrender.com';
  static const String _tokenKey = 'reportlink_auth_token';
  static const String _userKey = 'reportlink_api_user';

  Uri _url(String path) => Uri.parse('$baseUrl$path');

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _decodeResponse(http.Response response) async {
    Map<String, dynamic> data;
    try {
      data = Map<String, dynamic>.from(jsonDecode(response.body));
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['ok'] == false) {
      throw Exception(
        data['error']?.toString() ??
            'Server request failed (${response.statusCode}).',
      );
    }
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String location,
    required String profileInfo,
  }) async {
    final response = await http
        .post(
          _url('/admin-dashboard/api/register/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'fullName': fullName,
            'phone': phone,
            'email': email,
            'password': password,
            'location': location,
            'profileInfo': profileInfo,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = await _decodeResponse(response);
    final token = data['token']?.toString() ?? '';
    if (token.isEmpty) {
      throw Exception('The server did not issue a login token.');
    }

    await saveToken(token);
    final user = Map<String, dynamic>.from(data['user']);
    await saveUser(user);
    return user;
  }

  Future<Map<String, dynamic>> login(
    String emailOrPhone,
    String password,
  ) async {
    final response = await http
        .post(
          _url('/admin-dashboard/api/login/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': emailOrPhone.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = await _decodeResponse(response);
    final token = data['token']?.toString() ?? '';
    if (token.isEmpty) {
      throw Exception('The server did not issue a login token.');
    }

    await saveToken(token);
    final user = Map<String, dynamic>.from(data['user']);
    await saveUser(user);
    return user;
  }

  Future<Map<String, String>> authenticatedHeaders() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Your session has expired. Please sign in again.');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Map<String, dynamic>>> getReports() async {
    final response = await http
        .get(
          _url('/admin-dashboard/api/reports/'),
          headers: await authenticatedHeaders(),
        )
        .timeout(const Duration(seconds: 30));

    final data = await _decodeResponse(response);
    return (data['reports'] as List? ?? [])
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<Map<String, dynamic>> createReport(Map<String, dynamic> report) async {
    final response = await http
        .post(
          _url('/admin-dashboard/api/reports/'),
          headers: await authenticatedHeaders(),
          body: jsonEncode(report),
        )
        .timeout(const Duration(seconds: 45));

    final data = await _decodeResponse(response);
    return Map<String, dynamic>.from(data['report']);
  }

  Future<void> updateReportStatus({
    required String reportId,
    required String status,
    required String note,
  }) async {
    final response = await http
        .post(
          _url('/admin-dashboard/api/reports/$reportId/status/'),
          headers: await authenticatedHeaders(),
          body: jsonEncode({'status': status, 'note': note}),
        )
        .timeout(const Duration(seconds: 30));

    await _decodeResponse(response);
  }
}
