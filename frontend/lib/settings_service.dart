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
        maintenanceMessage:
            'The application is under maintenance. We apologize for the inconvenience.',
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

  static const List<String> _baseUrls = [
    'http://localhost:8000/admin-dashboard/api/public-settings/',
    'http:///admin-dashboard/api/public-settings/',
  ];

  AppPublicSettings _cache = AppPublicSettings.defaults();
  AppPublicSettings get cache => _cache;

  Future<AppPublicSettings> fetch() async {
    for (final url in _baseUrls) {
      try {
        final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 4));
        if (resp.statusCode == 200) {
          final map = jsonDecode(resp.body) as Map<String, dynamic>;
          _cache = AppPublicSettings.fromJson(map);
          return _cache;
        }
      } catch (_) {
        // try next url
      }
    }
    return _cache;
  }
}
