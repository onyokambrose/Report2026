import 'package:flutter/foundation.dart';

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AppPublicSettings {
  AppPublicSettings({
    required this.appName,
    required this.supportEmail,
    required this.supportPhone,
    required this.maintenanceMode,
    required this.maintenanceMessage,
    required this.emergencyNumber,
  });

  final String appName;
  final String supportEmail;
  final String supportPhone;
  final bool maintenanceMode;
  final String maintenanceMessage;
  final String emergencyNumber;

  static AppPublicSettings defaults() => AppPublicSettings(
    appName: 'ReportLink',
    supportEmail: '',
    supportPhone: '',
    maintenanceMode: false,
    maintenanceMessage: 'The application is under maintenance.',
    emergencyNumber: '999',
  );

  factory AppPublicSettings.fromJson(Map<String, dynamic> j) =>
      AppPublicSettings(
        appName: (j['app_name'] ?? 'ReportLink').toString(),
        supportEmail: (j['support_email'] ?? '').toString(),
        supportPhone: (j['support_phone'] ?? '').toString(),
        maintenanceMode: j['maintenance_mode'] == true,
        maintenanceMessage: (j['maintenance_message'] ?? '').toString(),
        emergencyNumber: (j['emergency_number'] ?? '999').toString(),
      );
}

class SettingsService {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  static const String baseUrl = 'https://report2026.onrender.com';

  AppPublicSettings _cache = AppPublicSettings.defaults();
  AppPublicSettings get cache => _cache;

  Future<AppPublicSettings> fetch() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/admin-dashboard/api/public-settings/'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        _cache = AppPublicSettings.fromJson(data);
      }
    } catch (e) {
      debugPrint('Settings API error: $e');
    }

    return _cache;
  }
}
