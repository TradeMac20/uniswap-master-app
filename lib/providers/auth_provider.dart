import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/cache_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = true;

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _initializeCache();
  }

  Future<void> _initializeCache() async {
    try {
      await CacheService.initialize();
      await _checkAuthStatus();
    } catch (e) {
      debugPrint('Error initializing cache: $e');
      await _checkAuthStatus();
    }
  }

  Future<void> _checkAuthStatus() async {
    try {
      _isAuthenticated = await CacheService.isAuthenticated();
      if (_isAuthenticated) {
        // Try to load cached user first
        _user = await CacheService.getCachedUser();

        // If no cached user, try to load from API
        if (_user == null) {
          try {
            await _loadUserProfile();
            // Cache the user data for future use
            if (_user != null) {
              await CacheService.cacheUser(_user!);
            }
          } catch (profileError) {
            // Profile loading failed, but user is still authenticated
            // This is not a critical error - user can continue with limited functionality
            debugPrint('Warning: Failed to load user profile during app initialization: $profileError');
            // Keep _isAuthenticated as true since token exists
          }
        }
      }
    } catch (e) {
      // Only set unauthenticated if there's a critical error (like no token)
      debugPrint('Error checking auth status: $e');
      _isAuthenticated = false;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      _user = await AuthService.getCurrentUser();
      // Cache user data
      if (_user != null) {
        await CacheService.cacheUser(_user!);
      }
    } catch (e) {
      _user = null;
      _isAuthenticated = false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      debugPrint('AuthProvider: Attempting login for email: $email');
      final response = await AuthService.login(email, password);
      debugPrint('AuthProvider: Login response received, token: ${response.actualToken != null ? 'present' : 'null'}');
      if (response.actualToken != null) {
        // Cache tokens
        await CacheService.cacheAuthToken(response.actualToken!);
        if (response.actualRefreshToken != null) {
          await CacheService.cacheRefreshToken(response.actualRefreshToken!);
        }


        _isAuthenticated = true;

        // Try to load user profile, but don't fail login if this fails
        try {
          await _loadUserProfile();
          // Ensure user data is cached for offline use
          if (_user != null) {
            await CacheService.cacheUser(_user!);
          }
        } catch (profileError) {
          // User was logged in successfully, but profile loading failed
          // This is not a critical error, so we don't fail the login
          debugPrint('Warning: Failed to load user profile after login: $profileError');
          // Try to use cached user data if available
          try {
            _user = await CacheService.getCachedUser();
          } catch (cacheError) {
            debugPrint('Warning: No cached user data available: $cacheError');
          }
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _isAuthenticated = false;
      _user = null;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? graduationDate,
    String? gender,
  }) async {
    try {
      final response = await AuthService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        phone: phone,
        graduationDate: graduationDate,
        gender: gender,
      );
      if (response.actualToken != null) {
        // Cache tokens
        await CacheService.cacheAuthToken(response.actualToken!);
        if (response.actualRefreshToken != null) {
          await CacheService.cacheRefreshToken(response.actualRefreshToken!);
        }

        _isAuthenticated = true;

        // Try to load user profile, but don't fail registration if this fails
        try {
          await _loadUserProfile();
          // Ensure user data is cached for offline use
          if (_user != null) {
            await CacheService.cacheUser(_user!);
          }
        } catch (profileError) {
          // User was registered successfully, but profile loading failed
          // This is not a critical error, so we don't fail the registration
          debugPrint('Warning: Failed to load user profile after registration: $profileError');
          // Try to use cached user data if available
          try {
            _user = await CacheService.getCachedUser();
          } catch (cacheError) {
            debugPrint('Warning: No cached user data available: $cacheError');
          }
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _isAuthenticated = false;
      _user = null;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await AuthService.logout();
    } catch (e) {
      // Even if logout fails, clear local state
      debugPrint('Warning: Logout API call failed: $e');
    } finally {
      // Clear all cached data for complete session cleanup
      await CacheService.clearAuthToken();
      await CacheService.clearRefreshToken();
      await CacheService.clearUserCache();
      await CacheService.clearRecentlyViewedCache();
      // Note: We don't clear all cache as user might want to keep other app data

      _user = null;
      _isAuthenticated = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    try {
      final updatedUser = await AuthService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      _user = updatedUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void updateUser(User updatedUser) {
    _user = updatedUser;
    // Cache the updated user data
    CacheService.cacheUser(updatedUser);
    notifyListeners();
  }

  Future<void> refreshUserProfile() async {
    if (_isAuthenticated) {
      try {
        await _loadUserProfile();
        notifyListeners();
      } catch (e) {
        // Profile refresh failed, but user remains authenticated
        debugPrint('Warning: Failed to refresh user profile: $e');
        // Don't throw - this is not a critical error
      }
    }
  }

}