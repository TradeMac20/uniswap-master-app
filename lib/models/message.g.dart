// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
  messageId: (json['message_id'] as num?)?.toInt(),
  senderId: (json['sender_id'] as num?)?.toInt(),
  receiverId: (json['receiver_id'] as num?)?.toInt(),
  messageBody: json['message_body'] as String?,
  sentAt: json['sent_at'] == null
      ? null
      : DateTime.parse(json['sent_at'] as String),
  senderName: json['sender_name'] as String?,
  receiverName: json['receiver_name'] as String?,
  senderEmail: json['sender_email'] as String?,
  receiverEmail: json['receiver_email'] as String?,
);

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'message_id': instance.messageId,
  'sender_id': instance.senderId,
  'receiver_id': instance.receiverId,
  'message_body': instance.messageBody,
  'sent_at': instance.sentAt?.toIso8601String(),
  'sender_name': instance.senderName,
  'receiver_name': instance.receiverName,
  'sender_email': instance.senderEmail,
  'receiver_email': instance.receiverEmail,
};
