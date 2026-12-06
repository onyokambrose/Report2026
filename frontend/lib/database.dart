import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';

class Database {
  Database._();
  static final Database instance = Database._();
  
  // When running on Chrome/Windows, localhost works.
  // When running on the phone, replace localhost with your PC's IP (e.g., 10.1.0.151).
  static const String _baseUrl = 'http://localhost:8000'; 

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final resp = await http.post(
        Uri.parse('$_baseUrl/admin-dashboard/api/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 5));
      
      final data = jsonDecode(resp.body);
      if (resp.statusCode == 200 && data['ok'] == true) {
        return data['user']; // Returns user info
      }
      return null; // Failed login
    } catch (e) {
      // ignore: avoid_print
      print("Network error: $e");
      return null;
    }
  }

  Future<Connection?> open() async {
    try {
      final connection = await Connection.open(
        Endpoint(
          host: 'localhost',
          port: 5432,
          database: 'reportlink',
          username: 'postgres',
          password: '2Keroos@4',
        ),
        settings: const ConnectionSettings(
          sslMode: SslMode.disable,
        ),
      );
      return connection;
    } catch (e) {
      // ignore: avoid_print
      print("Database connection error: $e");
      return null;
    }
  }
}
