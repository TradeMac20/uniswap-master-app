import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item.dart';
import '../models/user.dart';

class CacheService {
  static const String _userKey = 'cached_user';
  static const String _recentlyViewedKey = 'recently_viewed_items';
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _cacheMetadataKey = 'cache_metadata';

  // Cache expiration times (in milliseconds)
  static const int _userCacheExpiry = 24 * 60 * 60 * 1000; // 24 hours
  static const int _authTokenExpiry = 24 * 60 * 60 * 1000; // 24 hours (increased from 1 hour)
  static const int _refreshTokenExpiry = 7 * 24 * 60 * 60 * 1000; // 7 days
  static const int _itemCacheExpiry = 60 * 60 * 1000; // 1 hour

  // User caching
  static Future<void> cacheUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = user.toJson();
    await prefs.setString(_userKey, jsonEncode(userJson));
    await _setCacheMetadata(_userKey, _userCacheExpiry);
  }

  static Future<User?> getCachedUser() async {
    // Check if cache is still valid
    if (!await _isCacheValid(_userKey)) {
      // Cache expired, clean it up
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      try {
        final userMap = jsonDecode(userJson);
        return User.fromJson(userMap);
      } catch (e) {
        // Invalid cache, remove it
        await prefs.remove(_userKey);
        return null;
      }
    }
    return null;
  }

  static Future<void> clearUserCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Recently viewed items caching
  static Future<void> cacheRecentlyViewed(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = items.map((item) => item.toJson()).toList();
    await prefs.setString(_recentlyViewedKey, jsonEncode(itemsJson));
  }

  static Future<List<Item>> getCachedRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = prefs.getString(_recentlyViewedKey);
    if (itemsJson != null) {
      try {
        final itemsList = jsonDecode(itemsJson) as List<dynamic>;
        return itemsList.map((item) => Item.fromJson(item)).toList();
      } catch (e) {
        // Invalid cache, remove it
        await prefs.remove(_recentlyViewedKey);
        return [];
      }
    }
    return [];
  }

  static Future<void> clearRecentlyViewedCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentlyViewedKey);
  }

  // Auth token caching
  static Future<void> cacheAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authTokenKey, token);
    await _setCacheMetadata(_authTokenKey, _authTokenExpiry);
  }

  static Future<String?> getCachedAuthToken() async {
    // Check if token is still valid
    if (!await _isCacheValid(_authTokenKey)) {
      // Token expired, clean it up
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_authTokenKey);
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  static Future<void> clearAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
  }

  // Refresh token caching
  static Future<void> cacheRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, token);
    await _setCacheMetadata(_refreshTokenKey, _refreshTokenExpiry);
  }

  static Future<String?> getCachedRefreshToken() async {
    // Check if refresh token is still valid
    if (!await _isCacheValid(_refreshTokenKey)) {
      // Token expired, clean it up
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_refreshTokenKey);
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  static Future<void> clearRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_refreshTokenKey);
  }

  // Cache metadata management
  static Future<void> _setCacheMetadata(String key, int expiryMs) async {
    final prefs = await SharedPreferences.getInstance();
    final metadata = prefs.getString(_cacheMetadataKey);
    Map<String, dynamic> metadataMap = {};

    if (metadata != null) {
      try {
        metadataMap = jsonDecode(metadata);
      } catch (e) {
        metadataMap = {};
      }
    }

    metadataMap[key] = {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'expiry': expiryMs,
    };

    await prefs.setString(_cacheMetadataKey, jsonEncode(metadataMap));
  }

  static Future<bool> _isCacheValid(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final metadata = prefs.getString(_cacheMetadataKey);

    if (metadata == null) return false;

    try {
      final metadataMap = jsonDecode(metadata) as Map<String, dynamic>;
      final cacheInfo = metadataMap[key];

      if (cacheInfo == null) return false;

      final timestamp = cacheInfo['timestamp'] as int;
      final expiry = cacheInfo['expiry'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      return (now - timestamp) < expiry;
    } catch (e) {
      return false;
    }
  }

  static Future<void> _clearExpiredCache() async {
    final prefs = await SharedPreferences.getInstance();
    final metadata = prefs.getString(_cacheMetadataKey);

    if (metadata == null) return;

    try {
      final metadataMap = jsonDecode(metadata) as Map<String, dynamic>;
      final now = DateTime.now().millisecondsSinceEpoch;
      final keysToRemove = <String>[];

      metadataMap.forEach((key, value) {
        final timestamp = value['timestamp'] as int;
        final expiry = value['expiry'] as int;

        if ((now - timestamp) >= expiry) {
          keysToRemove.add(key);
          // Remove the actual cached data
          prefs.remove(key);
        }
      });

      // Remove expired metadata entries
      keysToRemove.forEach(metadataMap.remove);
      await prefs.setString(_cacheMetadataKey, jsonEncode(metadataMap));
    } catch (e) {
      // If metadata is corrupted, clear it
      await prefs.remove(_cacheMetadataKey);
    }
  }

  // Clear all cache
  static Future<void> clearAllCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Initialize cache service (call this on app startup)
  static Future<void> initialize() async {
    await _clearExpiredCache();
  }

  // Check if user is authenticated (has valid token)
  static Future<bool> isAuthenticated() async {
    final token = await getCachedAuthToken();
    return token != null && token.isNotEmpty;
  }

  // Check if refresh token is available and valid
  static Future<bool> hasValidRefreshToken() async {
    final token = await getCachedRefreshToken();
    return token != null && token.isNotEmpty;
  }

  // Get authentication status with details
  static Future<Map<String, dynamic>> getAuthStatus() async {
    final hasAuthToken = await isAuthenticated();
    final hasRefreshToken = await hasValidRefreshToken();
    final user = await getCachedUser();

    return {
      'isAuthenticated': hasAuthToken,
      'hasRefreshToken': hasRefreshToken,
      'hasUserData': user != null,
      'user': user,
    };
  }

  // Cache item for offline viewing
  static Future<void> cacheItem(Item item) async {
    final prefs = await SharedPreferences.getInstance();
    final itemKey = 'item_${item.item_id}';
    final itemJson = item.toJson();
    await prefs.setString(itemKey, jsonEncode(itemJson));
  }

  static Future<Item?> getCachedItem(int item_id) async {
    final prefs = await SharedPreferences.getInstance();
    final itemKey = 'item_$item_id';
    final itemJson = prefs.getString(itemKey);
    if (itemJson != null) {
      try {
        final itemMap = jsonDecode(itemJson);
        return Item.fromJson(itemMap);
      } catch (e) {
        await prefs.remove(itemKey);
        return null;
      }
    }
    return null;
  }

  // Cache search results
  static Future<void> cacheSearchResults(String query, List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    final searchKey = 'search_$query';
    final itemsJson = items.map((item) => item.toJson()).toList();
    await prefs.setString(searchKey, jsonEncode(itemsJson));
  }

  static Future<List<Item>?> getCachedSearchResults(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final searchKey = 'search_$query';
    final itemsJson = prefs.getString(searchKey);
    if (itemsJson != null) {
      try {
        final itemsList = jsonDecode(itemsJson) as List<dynamic>;
        return itemsList.map((item) => Item.fromJson(item)).toList();
      } catch (e) {
        await prefs.remove(searchKey);
        return null;
      }
    }
    return null;
  }
}