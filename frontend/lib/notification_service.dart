import 'dart:convert';

import 'package:http/http.dart' as http;

import 'database.dart';

class NotificationComment {
  NotificationComment({
    required this.id,
    required this.sender,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final String sender;
  final String body;
  final DateTime createdAt;

  bool get isAdmin => sender == 'admin';
  bool get isUser => sender == 'user';
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _base =
      '${Database.baseUrl}/admin-dashboard/api/notifications';

  Future<List<NotificationComment>> fetchComments(String notificationId) async {
    try {
      final headers = await Database.instance.authenticatedHeaders();

      final response = await http
          .get(Uri.parse('$_base/$notificationId/comments/'), headers: headers)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final comments = data['comments'] as List? ?? [];

      return comments.map((item) {
        final comment = Map<String, dynamic>.from(item);

        return NotificationComment(
          id: (comment['id'] as num).toInt(),
          sender: comment['sender'].toString(),
          body: comment['body'].toString(),
          createdAt: DateTime.parse(comment['created_at'].toString()),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> postComment({
    required String notificationId,
    required String userId,
    required String body,
  }) async {
    try {
      final headers = await Database.instance.authenticatedHeaders();

      final response = await http
          .post(
            Uri.parse('$_base/$notificationId/comments/post/'),
            headers: headers,
            body: jsonEncode({'user_id': userId, 'body': body.trim()}),
          )
          .timeout(const Duration(seconds: 20));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
