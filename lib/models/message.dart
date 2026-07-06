import 'package:json_annotation/json_annotation.dart';

part 'message.g.dart';

@JsonSerializable()
class Message {
  @JsonKey(name: 'message_id')
  final int? messageId;
  @JsonKey(name: 'sender_id')
  final int? senderId;
  @JsonKey(name: 'receiver_id')
  final int? receiverId;
  @JsonKey(name: 'message_body')
  final String? messageBody;
  @JsonKey(name: 'sent_at')
  final DateTime? sentAt;
  @JsonKey(name: 'item_id')
  final int? itemId;

  // Additional fields from joins
  @JsonKey(name: 'sender_name')
  final String? senderName;
  @JsonKey(name: 'receiver_name')
  final String? receiverName;
  @JsonKey(name: 'sender_email')
  final String? senderEmail;
  @JsonKey(name: 'receiver_email')
  final String? receiverEmail;

  Message({
    this.messageId,
    this.senderId,
    this.receiverId,
    this.messageBody,
    this.sentAt,
    this.itemId,
    this.senderName,
    this.receiverName,
    this.senderEmail,
    this.receiverEmail,
  });

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);
  Map<String, dynamic> toJson() => _$MessageToJson(this);

  // Get public message data
  Map<String, dynamic> getPublicData() {
    return {
      'message_id': messageId,
      'message_body': messageBody,
      'sent_at': sentAt?.toIso8601String(),
      'sender_name': senderName,
      'receiver_name': receiverName,
    };
  }

  // Get full message data
  Map<String, dynamic> getFullData() {
    return {
      'message_id': messageId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message_body': messageBody,
      'sent_at': sentAt?.toIso8601String(),
      'sender_name': senderName,
      'receiver_name': receiverName,
      'sender_email': senderEmail,
      'receiver_email': receiverEmail,
    };
  }

  // Check if message is from current user
  bool isFromUser(int userId) => senderId == userId;

  // Get display name for the other user
  String getOtherUserName(int currentUserId) {
    if (senderId == currentUserId) {
      return receiverName ?? 'Unknown';
    } else {
      return senderName ?? 'Unknown';
    }
  }

  // Get other user ID
  int? getOtherUserId(int currentUserId) {
    if (senderId == currentUserId) {
      return receiverId;
    } else {
      return senderId;
    }
  }
}