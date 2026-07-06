import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/models.dart';

class SocketService {
  static IO.Socket? _socket;
  static bool _isConnected = false;

  // Get socket instance
  static IO.Socket? get socket => _socket;

  // Check if connected
  static bool get isConnected => _isConnected;

  // Initialize socket connection
  static Future<void> initSocket(String token) async {
    if (_socket != null) {
      _socket!.dispose();
    }

    _socket = IO.io('https://uniswap-823282889017.europe-west3.run.app', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'auth': {
        'token': token,
      },
    });

    _socket!.onConnect((_) {
      print('Connected to socket server');
      _isConnected = true;
    });

    _socket!.onDisconnect((_) {
      print('Disconnected from socket server');
      _isConnected = false;
    });

    _socket!.onConnectError((error) {
      print('Socket connection error: $error');
      _isConnected = false;
    });

    _socket!.connect();
  }

  // Disconnect socket
  static void disconnect() {
    if (_socket != null) {
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
    }
  }

  // Send message
  static void sendMessage({
    required int receiverId,
    required String messageBody,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('send_message', {
        'receiver_id': receiverId,
        'message_body': messageBody,
      });
    } else {
      throw Exception('Socket not connected');
    }
  }

  // Join conversation
  static void joinConversation(int otherUserId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('join_conversation', {
        'other_user_id': otherUserId,
      });
    }
  }

  // Leave conversation
  static void leaveConversation(int otherUserId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('leave_conversation', {
        'other_user_id': otherUserId,
      });
    }
  }

  // Listen for new messages
  static void onNewMessage(Function(Message) callback) {
    if (_socket != null) {
      _socket!.on('new_message', (data) {
        try {
          final message = Message.fromJson(data);
          callback(message);
        } catch (e) {
          print('Error parsing message: $e');
        }
      });
    }
  }

  // Listen for message status updates
  static void onMessageStatus(Function(Map<String, dynamic>) callback) {
    if (_socket != null) {
      _socket!.on('message_status', (data) {
        if (data is Map<String, dynamic>) {
          callback(data);
        }
      });
    }
  }

  // Listen for user online status
  static void onUserOnline(Function(int) callback) {
    if (_socket != null) {
      _socket!.on('user_online', (data) {
        if (data is Map<String, dynamic> && data['user_id'] != null) {
          callback(data['user_id']);
        }
      });
    }
  }

  // Listen for user offline status
  static void onUserOffline(Function(int) callback) {
    if (_socket != null) {
      _socket!.on('user_offline', (data) {
        if (data is Map<String, dynamic> && data['user_id'] != null) {
          callback(data['user_id']);
        }
      });
    }
  }

  // Send typing indicator
  static void sendTyping(int receiverId, bool isTyping) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing', {
        'receiver_id': receiverId,
        'is_typing': isTyping,
      });
    }
  }

  // Listen for typing indicators
  static void onTyping(Function(int, bool) callback) {
    if (_socket != null) {
      _socket!.on('user_typing', (data) {
        if (data is Map<String, dynamic> &&
            data['sender_id'] != null &&
            data['is_typing'] != null) {
          callback(data['sender_id'], data['is_typing']);
        }
      });
    }
  }

  // Mark messages as read
  static void markMessagesAsRead(int conversationId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('mark_read', {
        'conversation_id': conversationId,
      });
    }
  }

  // Listen for read receipts
  static void onMessagesRead(Function(int) callback) {
    if (_socket != null) {
      _socket!.on('messages_read', (data) {
        if (data is Map<String, dynamic> && data['conversation_id'] != null) {
          callback(data['conversation_id']);
        }
      });
    }
  }

  // Remove all listeners
  static void removeAllListeners() {
    if (_socket != null) {
      _socket!.off('new_message');
      _socket!.off('message_status');
      _socket!.off('user_online');
      _socket!.off('user_offline');
      _socket!.off('user_typing');
      _socket!.off('messages_read');
    }
  }
}