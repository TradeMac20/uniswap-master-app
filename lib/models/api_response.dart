import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final String? error;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });

  static ApiResponse<T> fromJson<T>(Map<String, dynamic> json) =>
      _$ApiResponseFromJson<T>(json);
  Map<String, dynamic> toJson() => _$ApiResponseToJson(this);
}

@JsonSerializable()
class PaginationInfo {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNext;
  final bool hasPrev;

  PaginationInfo({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) =>
      _$PaginationInfoFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationInfoToJson(this);
}

@JsonSerializable(genericArgumentFactories: true)
class PaginatedResponse<T> {
  final List<T> items;
  final PaginationInfo pagination;

  PaginatedResponse({
    required this.items,
    required this.pagination,
  });

  static PaginatedResponse<T> fromJson<T>(Map<String, dynamic> json) =>
      _$PaginatedResponseFromJson<T>(json);
  Map<String, dynamic> toJson() => _$PaginatedResponseToJson(this);
}

@JsonSerializable()
class AuthResponse {
  final String? token;
  final String? refreshToken;
  final AuthUser? user;
  final String? accessToken;
  final String? refreshTokenData;
  final AuthUser? userData;
  final String? expiresIn;

  AuthResponse({
    this.token,
    this.refreshToken,
    this.user,
    this.accessToken,
    this.refreshTokenData,
    this.userData,
    this.expiresIn,
  });

  // Custom fromJson to handle both old and new backend formats
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Check if response has nested data structure (new backend format)
    if (json['data'] != null && json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;

      return AuthResponse(
        token: data['accessToken'] as String?,
        refreshToken: data['refreshToken'] as String?,
        user: data['user'] != null ? AuthUser.fromJson(data['user']) : null,
        accessToken: data['accessToken'] as String?,
        refreshTokenData: data['refreshToken'] as String?,
        userData: data['user'] != null ? AuthUser.fromJson(data['user']) : null,
        expiresIn: data['expiresIn'] as String?,
      );
    }

    // Fallback to old format
    return AuthResponse(
      token: json['token'] as String?,
      refreshToken: json['refreshToken'] as String?,
      user: json['user'] != null ? AuthUser.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);

  // Helper to get the actual token (handles both formats)
  String? get actualToken => token ?? accessToken;

  // Helper to get the actual refresh token
  String? get actualRefreshToken => refreshToken ?? refreshTokenData;

  // Helper to get the actual user
  AuthUser? get actualUser => user ?? userData;
}

class AuthUser {
  final dynamic userId; // Can be int or String (email)
  final String? firstName;
  final String? lastName;
  final String? email;

  AuthUser({
    this.userId,
    this.firstName,
    this.lastName,
    this.email,
  });

  // Factory method to create AuthUser from JSON
  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      userId: json['user_id'] ?? json['userId'], // Handle both backend formats
      firstName: json['first_name'] ?? json['firstName'],
      lastName: json['last_name'] ?? json['lastName'],
      email: json['email'],
    );
  }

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
}