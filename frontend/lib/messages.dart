import 'package:flutter/foundation.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'database.dart';

class Message {
  Message({
    required this.id,
    required this.userId,
    required this.sender,
    required this.body,
    required this.read,
    required this.createdAt,
  });

  final int id;
  final String userId;
  final String sender;
  final String body;
  bool read;
  final DateTime createdAt;

  bool get isAdmin => sender == 'admin';
  bool get isUser => sender == 'user';
}

class MessagesService {
  MessagesService._();

  static final MessagesService instance = MessagesService._();

  static const String _baseUrl =
      'https://report2026.onrender.com/admin-dashboard/api/messages';

  Future<List<Message>> loadThread(String userId) async {
    try {
      final headers = await Database.instance.authenticatedHeaders();

      final response = await http
          .get(Uri.parse('$_baseUrl/$userId/'), headers: headers)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final messages = data['messages'] as List? ?? [];

      return messages.map((item) {
        final message = item as Map<String, dynamic>;

        return Message(
          id: (message['id'] as num).toInt(),
          userId: message['user_id'].toString(),
          sender: message['sender'].toString(),
          body: message['body'].toString(),
          read: message['read'] == true,
          createdAt: DateTime.parse(message['created_at'].toString()),
        );
      }).toList();
    } catch (e) {
      debugPrint('Load messages error: $e');
      return [];
    }
  }

  Future<bool> sendMessage({
    required String userId,
    required String body,
    required String sender,
  }) async {
    try {
      final headers = await Database.instance.authenticatedHeaders();

      final response = await http
          .post(
            Uri.parse('$_baseUrl/$userId/'),
            headers: headers,
            body: jsonEncode({'body': body.trim()}),
          )
          .timeout(const Duration(seconds: 20));

      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Send message error: $e');
      return false;
    }
  }

  Future<void> markRead({
    required String userId,
    required String fromSender,
  }) async {
    // The backend marks incoming messages as read when the thread is loaded.
    await loadThread(userId);
  }

  Future<int> unreadFromAdmin(String userId) async {
    try {
      final messages = await loadThread(userId);

      return messages
          .where((message) => message.sender == 'admin' && !message.read)
          .length;
    } catch (e) {
      debugPrint('Unread messages error: $e');
      return 0;
    }
  }
}
