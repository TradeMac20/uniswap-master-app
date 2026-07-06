import 'dart:convert';
import 'api_service.dart';
import 'cache_service.dart';
import '../models/message.dart';

class MessagesService {
  // Send a new message
  static Future<void> sendMessage({
    required dynamic senderId,
    required dynamic receiverId,
    required String messageBody,
    int? itemId,
  }) async {
    try {
      // Debug authentication status
      await ApiService.debugAuthStatus();

      final response = await ApiService.postWithRetry(
        '/messages',
        body: {
          'sender_id': senderId,
          'receiver_id': receiverId,
          'message_body': messageBody,
          'item_id': itemId,
        },
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] != 'success') {
        throw Exception(responseData['message'] ?? 'Failed to send message');
      }
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Get conversation messages with a specific user
  static Future<List<Message>> getConversationMessages(
    dynamic otherUserId, {
    int? itemId,
    int page = 1,
    int limit = 50,
  }) async {
    // Validate that otherUserId is not null
    if (otherUserId == null) {
      throw Exception('User ID cannot be null');
    }

    try {
      String endpoint = '/messages/conversation/$otherUserId?page=$page&limit=$limit';
      if (itemId != null) {
        endpoint += '&item_id=$itemId';
      }

      final response = await ApiService.get(endpoint);

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        final messagesData = responseData['data']['messages'] as List<dynamic>? ?? [];
        return messagesData.map((msg) => Message.fromJson(msg)).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch messages');
      }
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  // Get user's conversations
  static Future<List<Map<String, dynamic>>> getUserConversations({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await ApiService.get(
        '/messages/conversations?page=$page&limit=$limit',
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        final conversations = responseData['data']['conversations'] as List<dynamic>? ?? [];
        return conversations.map((conv) => conv as Map<String, dynamic>).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch conversations');
      }
    } catch (e) {
      throw Exception('Failed to fetch conversations: $e');
    }
  }

  // Get user's messages
  static Future<List<Message>> getUserMessages(
    dynamic userId, {
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await ApiService.get(
        '/messages/user/$userId?page=$page&limit=$limit',
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        final messagesData = responseData['data']['messages'] as List<dynamic>? ?? [];
        return messagesData.map((msg) => Message.fromJson(msg)).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch user messages');
      }
    } catch (e) {
      throw Exception('Failed to fetch user messages: $e');
    }
  }

  // Mark messages as read
  static Future<void> markMessagesAsRead({
    required dynamic userId,
    required dynamic otherUserId,
    int? itemId,
  }) async {
    try {
      String endpoint = '/messages/read/$userId/$otherUserId';
      if (itemId != null) {
        endpoint += '?item_id=$itemId';
      }

      final response = await ApiService.put(endpoint);

      final responseData = jsonDecode(response.body);

      if (responseData['status'] != 'success') {
        throw Exception(responseData['message'] ?? 'Failed to mark messages as read');
      }
    } catch (e) {
      throw Exception('Failed to mark messages as read: $e');
    }
  }

  // Get unread message count
  static Future<int> getUnreadMessageCount(dynamic userId) async {
    try {
      final response = await ApiService.get('/messages/unread/$userId');

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        return responseData['data']['unreadCount'] as int? ?? 0;
      } else {
        return 0;
      }
    } catch (e) {
      return 0;
    }
  }

  // Delete a message
  static Future<void> deleteMessage(int messageId) async {
    try {
      final response = await ApiService.delete('/messages/$messageId');

      final responseData = jsonDecode(response.body);

      if (responseData['status'] != 'success') {
        throw Exception(responseData['message'] ?? 'Failed to delete message');
      }
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  // Get unread message count for current user (convenience method)
  static Future<int> getCurrentUserUnreadCount() async {
    try {
      // Get current user from cache service
      final user = await CacheService.getCachedUser();
      final userId = user?.userId;
      if (userId == null) return 0;

      final response = await ApiService.get('/messages/unread/$userId');
      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        return responseData['data']['unread_count'] as int? ?? 0;
      } else {
        return 0;
      }
    } catch (e) {
      print('Failed to get unread message count: $e');
      return 0;
    }
  }

  // Mark all messages in a conversation as read
  static Future<bool> markConversationAsRead(int otherUserId) async {
    try {
      final response = await ApiService.post('/messages/mark-read/$otherUserId');
      final responseData = jsonDecode(response.body);

      return responseData['status'] == 'success';
    } catch (e) {
      print('Failed to mark conversation as read: $e');
      return false;
    }
  }

  // Mark a specific message as read
  static Future<bool> markMessageAsRead(int messageId) async {
    try {
      final response = await ApiService.post('/messages/$messageId/read');
      final responseData = jsonDecode(response.body);

      return responseData['status'] == 'success';
    } catch (e) {
      print('Failed to mark message as read: $e');
      return false;
    }
  }

  // Test authentication status for messages
  static Future<bool> testMessageAuth() async {
    try {
      await ApiService.debugAuthStatus();
      final response = await ApiService.get('/messages/conversations?page=1&limit=1');
      return true;
    } catch (e) {
      print('MessagesService: Auth test failed: $e');
      return false;
    }
  }
}