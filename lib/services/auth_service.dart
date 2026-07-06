import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'api_service.dart';
import 'cache_service.dart';

class AuthService {
  // Login user
  static Future<AuthResponse> login(String email, String password) async {
    try {
      debugPrint('AuthService: Sending login request for email: $email');
      final response = await ApiService.post(
        '/auth/login',
        body: {
          'email': email,
          'password': password,
        },
        includeAuth: false, // Don't include auth token for login
        timeout: const Duration(seconds: 60), // Longer timeout for auth operations
      );

      debugPrint('AuthService: Received response with status: ${response.statusCode}');
      debugPrint('AuthService: Response body: ${response.body}');

      final responseData = jsonDecode(response.body);
      debugPrint('AuthService: Parsed response data: $responseData');

      final authResponse = AuthResponse.fromJson(responseData);
      debugPrint('AuthService: Created AuthResponse with token: ${authResponse.actualToken != null ? 'present' : 'null'}');

      // Store the token if login successful
      if (authResponse.actualToken != null) {
        await ApiService.setAuthToken(authResponse.actualToken!);
        debugPrint('AuthService: Token stored successfully');
      }

      // Also store refresh token if available
      if (authResponse.actualRefreshToken != null) {
        await CacheService.cacheRefreshToken(authResponse.actualRefreshToken!);
        debugPrint('AuthService: Refresh token stored successfully');
      }

      return authResponse;
    } catch (e) {
      debugPrint('AuthService: Login failed with error: $e');
      throw Exception('Login failed: $e');
    }
  }

  // Register new user
  static Future<AuthResponse> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? graduationDate,
    String? gender,
  }) async {
    try {
      final response = await ApiService.post(
        '/auth/register',
        body: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
          if (phone != null) 'phone': phone,
          if (graduationDate != null) 'graduation_date': graduationDate,
          if (gender != null) 'gender': gender,
        },
        includeAuth: false, // Don't include auth token for registration
        timeout: const Duration(seconds: 60), // Longer timeout for auth operations
      );

      final responseData = jsonDecode(response.body);
      final authResponse = AuthResponse.fromJson(responseData);

      // Store the token if registration successful
      if (authResponse.token != null) {
        await ApiService.setAuthToken(authResponse.token!);
      }

      return authResponse;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // Logout user
  static Future<void> logout() async {
    try {
      // Call logout endpoint if it exists
      await ApiService.post('/auth/logout');
    } catch (e) {
      // Even if the API call fails, we should clear local token
      print('Logout API call failed: $e');
    } finally {
      // Always clear the local token
      await ApiService.removeAuthToken();
    }
  }

  // Get current user profile
  static Future<User> getCurrentUser() async {
    try {
      final response = await ApiService.get('/users/profile/me', timeout: const Duration(seconds: 45));
      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success' && responseData['data'] != null) {
        return User.fromJson(responseData['data']['user']);
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get user profile');
      }
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Update user profile
  static Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? graduationDate,
    String? gender,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (firstName != null) updateData['first_name'] = firstName;
      if (lastName != null) updateData['last_name'] = lastName;
      if (phone != null) updateData['phone'] = phone;
      if (graduationDate != null) updateData['graduation_date'] = graduationDate;
      if (gender != null) updateData['gender'] = gender;

      final response = await ApiService.put(
        '/users/profile/me',
        body: updateData,
      );

      final responseData = jsonDecode(response.body);

      if (responseData is Map<String, dynamic>) {
        return User.fromJson(responseData);
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Change password
  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiService.post(
        '/auth/change-password',
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } catch (e) {
      throw Exception('Failed to change password: $e');
    }
  }

  // Delete user account
  static Future<void> deleteAccount() async {
    try {
      await ApiService.delete('/users/profile/me');
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    return await ApiService.isAuthenticated();
  }

  // Refresh token (if backend supports it)
  static Future<String?> refreshToken() async {
    try {
      final refreshToken = await CacheService.getCachedRefreshToken();
      if (refreshToken == null) {
        print('AuthService: No refresh token available');
        return null;
      }

      final response = await ApiService.post('/auth/refresh', body: {
        'refreshToken': refreshToken
      }, includeAuth: false);

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success' && responseData['data'] != null) {
        final newAccessToken = responseData['data']['accessToken'];
        final newRefreshToken = responseData['data']['refreshToken'];

        if (newAccessToken != null) {
          await ApiService.setAuthToken(newAccessToken);
          print('AuthService: Access token refreshed successfully');

          // Update refresh token if provided
          if (newRefreshToken != null) {
            await CacheService.cacheRefreshToken(newRefreshToken);
            print('AuthService: Refresh token updated');
          }

          return newAccessToken;
        }
      }

      print('AuthService: Invalid refresh response');
      return null;
    } catch (e) {
      print('AuthService: Token refresh failed: $e');
      return null;
    }
  }
}