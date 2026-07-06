import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  @JsonKey(name: 'user_id')
  final dynamic userId; // Can be int or String (email)
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  final String? email;
  @JsonKey(name: 'graduation_date')
  final String? graduationDate;
  final String? phone;
  final String? gender;
  @JsonKey(name: 'profile_image_url')
  final String? profileImageUrl;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  User({
    this.userId,
    this.firstName,
    this.lastName,
    this.email,
    this.graduationDate,
    this.phone,
    this.gender,
    this.profileImageUrl,
    this.createdAt,
  });

  // Helper method to get userId as string
  String? get userIdAsString {
    if (userId is String) return userId as String;
    if (userId is int) return userId.toString();
    return null;
  }

  // Helper method to get userId as int if possible
  int? get userIdAsInt {
    if (userId is int) return userId as int;
    if (userId is String) {
      return int.tryParse(userId as String);
    }
    return null;
  }

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  // Get full name
  String get fullName => '${firstName ?? ''} ${lastName ?? ''}'.trim();

  // Get public profile (without sensitive data)
  Map<String, dynamic> getPublicProfile() {
    return {
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Get full profile
  Map<String, dynamic> getFullProfile() {
    return {
      'user_id': userId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'graduation_date': graduationDate,
      'phone': phone,
      'gender': gender,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}