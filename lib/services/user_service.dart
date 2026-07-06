import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';

class UserService {
  // Get current user profile
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await ApiService.get('/users/profile/me');
      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success' && responseData['data'] != null) {
        return responseData['data']['user'] as Map<String, dynamic>;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get profile');
      }
    } catch (e) {
      throw Exception('Failed to get profile: $e');
    }
  }

  // Update current user profile
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> updateData) async {
    try {
      final response = await ApiService.put('/users/profile', body: updateData);
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final userData = responseData['data']?['user'] ?? responseData;
      return userData as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Get user by ID (public profile)
  static Future<Map<String, dynamic>> getUserById(int userId) async {
    try {
      final response = await ApiService.get('/users/$userId');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final userData = responseData['data'] ?? responseData;
      return userData as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Get current user statistics
  static Future<Map<String, dynamic>> getUserStats() async {
    try {
      final response = await ApiService.get('/users/profile/stats');
      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success' && responseData['data'] != null) {
        return responseData['data']['stats'] as Map<String, dynamic>;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get user stats');
      }
    } catch (e) {
      throw Exception('Failed to get user stats: $e');
    }
  }

  // Search users
  static Future<List<Map<String, dynamic>>> searchUsers(
    String query, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await ApiService.get('/users/search?q=$query&page=$page&limit=$limit');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final usersData = responseData['data']?['users'] ?? responseData;
      return (usersData as List<dynamic>?)
          ?.map((user) => user as Map<String, dynamic>)
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  // Delete current user account
  static Future<void> deleteAccount() async {
    try {
      await ApiService.delete('/users/delete-account');
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }

  // Check if email exists
  static Future<Map<String, dynamic>> checkEmailExists(String email) async {
    try {
      final response = await ApiService.post('/users/check-email', body: {'email': email});
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final resultData = responseData['data'] ?? responseData;
      return resultData as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to check email: $e');
    }
  }

  // Get user's public items
  static Future<List<Map<String, dynamic>>> getUserItems(
    int userId, {
    String? status,
  }) async {
    try {
      final queryParams = status != null ? '?status=$status' : '';
      final response = await ApiService.get('/users/$userId/items$queryParams');
      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success' && responseData['data'] != null) {
        final itemsData = responseData['data']['items'];
        return (itemsData as List<dynamic>?)
            ?.map((item) => item as Map<String, dynamic>)
            .toList() ?? [];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get user items');
      }
    } catch (e) {
      throw Exception('Failed to get user items: $e');
    }
  }

  // Get user dashboard data
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await ApiService.get('/users/dashboard');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final dashboardData = responseData['data'] ?? responseData;
      return dashboardData as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to get dashboard: $e');
    }
  }
}