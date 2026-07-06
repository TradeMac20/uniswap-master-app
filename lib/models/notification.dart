class AppNotification {
  final int notificationId;
  final int userId;
  final String type;
  final String title;
  final String message;
  final int? itemId;
  final String? itemName;
  final String? itemPrice;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.notificationId,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.itemId,
    this.itemName,
    this.itemPrice,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      notificationId: json['notification_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      itemId: json['item_id'],
      itemName: json['item_name'],
      itemPrice: json['item_price'],
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'user_id': userId,
      'type': type,
      'title': title,
      'message': message,
      'item_id': itemId,
      'item_name': itemName,
      'item_price': itemPrice,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Get notification icon based on type
  String get icon {
    switch (type) {
      case 'item_sold':
        return '💰';
      case 'item_purchased':
        return '🛒';
      case 'system':
        return 'ℹ️';
      case 'message':
        return '💬';
      default:
        return '🔔';
    }
  }

  // Get notification color based on type
  String get color {
    switch (type) {
      case 'item_sold':
        return '#4CAF50'; // Green
      case 'item_purchased':
        return '#2196F3'; // Blue
      case 'system':
        return '#FF9800'; // Orange
      case 'message':
        return '#9C27B0'; // Purple
      default:
        return '#757575'; // Grey
    }
  }

  // Get formatted time
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  // Create a copy with updated fields
  AppNotification copyWith({
    int? notificationId,
    int? userId,
    String? type,
    String? title,
    String? message,
    int? itemId,
    String? itemName,
    String? itemPrice,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemPrice: itemPrice ?? this.itemPrice,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}