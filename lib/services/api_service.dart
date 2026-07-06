import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'cache_service.dart';
import '../models/item.dart';
import '../models/api_response.dart';

class ApiService {
  static const String baseUrl = 'https://uniswap-823282889017.europe-west3.run.app/api';

  // Get stored auth token
  static Future<String?> getAuthToken() async {
    return await CacheService.getCachedAuthToken();
  }

  // Store auth token
  static Future<void> setAuthToken(String token) async {
    await CacheService.cacheAuthToken(token);
  }

  // Remove auth token
  static Future<void> removeAuthToken() async {
    await CacheService.clearAuthToken();
  }

  // Get default headers
  static Future<Map<String, String>> getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getAuthToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
        print('ApiService: Added auth token to headers');
      } else {
        print('ApiService: No auth token available');
      }
    }

    return headers;
  }

  // Generic GET request
  static Future<http.Response> get(String endpoint, {bool includeAuth = true, Duration? timeout}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await getHeaders(includeAuth: includeAuth);

    final client = http.Client();
    try {
      final response = await client.get(url, headers: headers).timeout(timeout ?? const Duration(seconds: 30));
      return _handleResponse(response);
    } finally {
      client.close();
    }
  }

  // Generic POST request
  static Future<http.Response> post(String endpoint, {Map<String, dynamic>? body, bool includeAuth = true, Duration? timeout}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await getHeaders(includeAuth: includeAuth);

    final client = http.Client();
    try {
      final response = await client.post(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ).timeout(timeout ?? const Duration(seconds: 30));
      return _handleResponse(response);
    } finally {
      client.close();
    }
  }

  // Generic PUT request
  static Future<http.Response> put(String endpoint, {Map<String, dynamic>? body, bool includeAuth = true, Duration? timeout}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await getHeaders(includeAuth: includeAuth);

    final client = http.Client();
    try {
      final response = await client.put(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ).timeout(timeout ?? const Duration(seconds: 30));
      return _handleResponse(response);
    } finally {
      client.close();
    }
  }

  // Generic DELETE request
  static Future<http.Response> delete(String endpoint, {bool includeAuth = true, Duration? timeout}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await getHeaders(includeAuth: includeAuth);

    final client = http.Client();
    try {
      final response = await client.delete(url, headers: headers).timeout(timeout ?? const Duration(seconds: 30));
      return _handleResponse(response);
    } finally {
      client.close();
    }
  }

  // Attempt to refresh the access token using refresh token
  static Future<String?> _attemptTokenRefresh() async {
    try {
      final refreshToken = await CacheService.getCachedRefreshToken();
      if (refreshToken == null) {
        print('🔄 ApiService: No refresh token available');
        return null;
      }

      print('🔄 ApiService: Attempting token refresh...');
      final response = await post('/auth/refresh', body: {
        'refreshToken': refreshToken
      }, includeAuth: false);

      print('🔄 ApiService: Refresh response status: ${response.statusCode}');
      final responseData = jsonDecode(response.body);
      print('🔄 ApiService: Refresh response: $responseData');

      if (responseData['status'] == 'success' && responseData['data'] != null) {
        final newToken = responseData['data']['accessToken'];
        if (newToken != null) {
          await setAuthToken(newToken);
          print('✅ ApiService: Token refreshed successfully');
          return newToken;
        }
      }

      print('❌ ApiService: Token refresh response invalid');
      return null;
    } catch (e) {
      print('❌ ApiService: Token refresh failed: $e');
      return null;
    }
  }

  // Retry request with new token
  static Future<http.Response> _retryRequestWithNewToken(http.BaseRequest originalRequest, String newToken) async {
    print('ApiService: Retrying request with new token');

    // Create new request with updated authorization header
    final newHeaders = Map<String, String>.from(originalRequest.headers);
    newHeaders['Authorization'] = 'Bearer $newToken';

    if (originalRequest is http.Request) {
      // Handle Request type
      final newRequest = http.Request(originalRequest.method, originalRequest.url)
        ..headers.addAll(newHeaders);

      // Copy body if present
      if (originalRequest.body.isNotEmpty) {
        newRequest.body = originalRequest.body;
      }

      final streamedResponse = await newRequest.send();
      final response = await http.Response.fromStream(streamedResponse);
      return response; // Don't recursively call _handleResponse to avoid infinite loop
    } else {
      // Handle other request types (like MultipartRequest)
      originalRequest.headers['Authorization'] = 'Bearer $newToken';

      final streamedResponse = await originalRequest.send();
      final response = await http.Response.fromStream(streamedResponse);
      return response; // Don't recursively call _handleResponse to avoid infinite loop
    }
  }

  // Handle HTTP response with automatic token refresh
  static Future<http.Response> _handleResponse(http.Response response) async {
    print('ApiService: Response status: ${response.statusCode} for ${response.request?.url}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    } else if (response.statusCode == 401) {
      print('ApiService: 401 Unauthorized - attempting token refresh');

      // Try to refresh token
      try {
        final newToken = await _attemptTokenRefresh();
        if (newToken != null) {
          print('ApiService: Token refreshed successfully, retrying request');
          // Retry the original request with new token
          return await _retryRequestWithNewToken(response.request!, newToken);
        } else {
          print('ApiService: Token refresh failed, clearing tokens');
          await removeAuthToken();
          await CacheService.clearRefreshToken();
          throw Exception('Session expired. Please login again.');
        }
      } catch (refreshError) {
        print('ApiService: Token refresh error: $refreshError');
        await removeAuthToken();
        await CacheService.clearRefreshToken();
        throw Exception('Session expired. Please login again.');
      }
    } else {
      // Try to parse error message from response
      try {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['message'] ?? errorData['error'] ?? 'Unknown error';
        print('ApiService: Error response: $errorMessage');
        throw Exception('HTTP ${response.statusCode}: $errorMessage');
      } catch (e) {
        print('ApiService: Failed to parse error response: ${response.body}');
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    }
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    return await CacheService.isAuthenticated();
  }

  // Debug authentication status
  static Future<void> debugAuthStatus() async {
    final token = await getAuthToken();
    final isAuth = await isAuthenticated();
    final authStatus = await CacheService.getAuthStatus();
    print('ApiService Debug:');
    print('  - Token exists: ${token != null}');
    print('  - Token length: ${token?.length ?? 0}');
    print('  - Is authenticated: $isAuth');
    print('  - Auth status: $authStatus');
    print('  - Token preview: ${token != null ? '${token.substring(0, token.length > 20 ? 20 : token.length)}...' : 'null'}');
  }

  // Force token refresh
  static Future<void> forceTokenRefresh() async {
    print('ApiService: Forcing token refresh...');
    await removeAuthToken();
    // This will force the user to login again
  }

  // Proactive token refresh (call this periodically)
  static Future<void> refreshTokenIfNeeded() async {
    try {
      final token = await getAuthToken();
      if (token == null) return;

      // Check if token is close to expiry (within 1 hour for 7-day tokens)
      // For now, we'll attempt refresh on every call - in production you'd decode JWT to check expiry
      final newToken = await _attemptTokenRefresh();
      if (newToken != null) {
        print('ApiService: Proactive token refresh successful');
      }
    } catch (e) {
      print('ApiService: Proactive token refresh failed: $e');
    }
  }

  // Enhanced POST request with automatic retry on auth failure
  static Future<http.Response> postWithRetry(String endpoint, {
    Map<String, dynamic>? body,
    bool includeAuth = true,
    Duration? timeout,
    int maxRetries = 1
  }) async {
    int attempts = 0;
    while (attempts <= maxRetries) {
      try {
        return await post(endpoint, body: body, includeAuth: includeAuth, timeout: timeout);
      } catch (e) {
        if (e.toString().contains('Unauthorized') && attempts < maxRetries) {
          print('ApiService: Auth failed, attempting token refresh...');
          await forceTokenRefresh();
          attempts++;
        } else {
          rethrow;
        }
      }
    }
    throw Exception('Max retries exceeded');
  }

  // Fetch all items
  static Future<List<Item>> fetchItems({int page = 1, int limit = 20}) async {
    try {
      final response = await get('/items?page=$page&limit=$limit', includeAuth: false);

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // Check if response is successful
      if (responseData['status'] != 'success') {
        throw Exception('API returned error: ${responseData['message'] ?? 'Unknown error'}');
      }

      final data = responseData['data'] as Map<String, dynamic>;
      final itemsJson = data['items'] as List<dynamic>;

      // Parse items
      final items = itemsJson.map((itemJson) => Item.fromJson(itemJson as Map<String, dynamic>)).toList();

      return items;
    } catch (e) {
      throw Exception('Failed to fetch items: $e');
    }
  }

  // Upload image
  static Future<String> uploadImage(File imageFile) async {
    try {
      print('ApiService: Starting image upload...');
      final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/uploads/image'));

      // Add authorization header
      final headers = await getHeaders(includeAuth: true);
      request.headers.addAll(headers);

      // Get file info
      final fileLength = await imageFile.length();
      final fileName = imageFile.path.split(Platform.pathSeparator).last;

      print('ApiService: File info - Name: $fileName, Size: $fileLength bytes');

      // Add image file with proper filename
      final fileStream = http.ByteStream(imageFile.openRead());
      final multipartFile = http.MultipartFile(
        'image',
        fileStream,
        fileLength,
        filename: fileName,
      );

      request.files.add(multipartFile);

      print('ApiService: Sending upload request...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('ApiService: Upload response status: ${response.statusCode}');

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      print('ApiService: Upload response: $responseData');

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        // Return the Google Drive URL from the response
        final fileUrl = responseData['data']['fileUrl'];
        print('ApiService: Upload successful, URL: $fileUrl');
        return fileUrl;
      } else {
        final errorMessage = responseData['message'] ?? 'Unknown error';
        print('ApiService: Upload failed: $errorMessage');
        throw Exception('Upload failed: $errorMessage');
      }
    } catch (e) {
      print('ApiService: Upload error: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  // Notification methods
  static Future<List<Map<String, dynamic>>> getNotifications({
    bool? isRead,
    String? type,
    int limit = 50,
    int offset = 0
  }) async {
    try {
      final queryParams = <String, String>{};
      if (isRead != null) queryParams['is_read'] = isRead.toString();
      if (type != null) queryParams['type'] = type;
      queryParams['limit'] = limit.toString();
      queryParams['offset'] = offset.toString();

      final queryString = queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
      final endpoint = '/notifications${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await get(endpoint);
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>;
        return List<Map<String, dynamic>>.from(data['notifications'] ?? []);
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch notifications');
      }
    } catch (e) {
      throw Exception('Failed to get notifications: $e');
    }
  }

  static Future<int> getUnreadNotificationCount() async {
    try {
      final response = await get('/notifications/unread-count');
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>;
        return data['unread_count'] ?? 0;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get unread count');
      }
    } catch (e) {
      throw Exception('Failed to get unread notification count: $e');
    }
  }

  static Future<Map<String, dynamic>> markNotificationAsRead(int notificationId) async {
    try {
      final response = await put('/notifications/$notificationId/read');
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>;
        return data['notification'];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to mark notification as read');
      }
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  static Future<int> markAllNotificationsAsRead() async {
    try {
      final response = await put('/notifications/mark-all-read');
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>;
        return data['marked_count'] ?? 0;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to mark all notifications as read');
      }
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  static Future<void> deleteNotification(int notificationId) async {
    try {
      await delete('/notifications/$notificationId');
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  // Checkout methods
  static Future<Map<String, dynamic>> purchaseItem(int itemId, {
    required String paymentMethod,
    String? notes
  }) async {
    try {
      final body = {
        'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
      };

      final response = await post('/checkout/$itemId', body: body);
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        return responseData['data'];
      } else {
        throw Exception(responseData['message'] ?? 'Failed to purchase item');
      }
    } catch (e) {
      throw Exception('Failed to purchase item: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getPurchaseHistory({
    String type = 'purchased',
    int limit = 50
  }) async {
    try {
      final queryParams = 'type=$type&limit=$limit';
      final response = await get('/checkout/history?$queryParams');
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      if (responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>;
        return List<Map<String, dynamic>>.from(data['history'] ?? []);
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch purchase history');
      }
    } catch (e) {
      throw Exception('Failed to get purchase history: $e');
    }
  }
}