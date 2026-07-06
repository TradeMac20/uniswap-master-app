// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  userId: json['user_id'], // Keep as dynamic to handle both int and String
  firstName: json['first_name'] as String?,
  lastName: json['last_name'] as String?,
  email: json['email'] as String?,
  graduationDate: json['graduation_date'] as String?,
  phone: json['phone'] as String?,
  gender: json['gender'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'user_id': instance.userId,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'email': instance.email,
  'graduation_date': instance.graduationDate,
  'phone': instance.phone,
  'gender': instance.gender,
  'created_at': instance.createdAt?.toIso8601String(),
};
