import 'dart:convert';
import '../models/models.dart';
import '../models/wishlist_item.dart';
import 'api_service.dart';

class WishlistService {
  // Add item to wishlist
  static Future<WishlistItem> addToWishlist(int item_id) async {
    try {
      final response = await ApiService.post(
        '/wishlist',
        body: {
          'item_id': item_id,
        },
      );

      final responseData = jsonDecode(response.body);
      return WishlistItem.fromJson(responseData['data']['wishlist_item']);
    } catch (e) {
      throw Exception('Failed to add item to wishlist: $e');
    }
  }

  // Remove item from wishlist
  static Future<void> removeFromWishlist(int item_id) async {
    try {
      await ApiService.delete('/wishlist/$item_id');
    } catch (e) {
      throw Exception('Failed to remove item from wishlist: $e');
    }
  }

  // Get user's wishlist
  static Future<PaginatedResponse<WishlistItem>> getUserWishlist({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await ApiService.get('/wishlist?page=$page&limit=$limit');

      final responseData = jsonDecode(response.body);
      final wishlistItems = (responseData['data']['wishlist'] as List<dynamic>?)
          ?.map((item) => WishlistItem.fromJson(item))
          .toList() ?? [];

      final pagination = PaginationInfo.fromJson(responseData['data']['pagination']);

      return PaginatedResponse(items: wishlistItems, pagination: pagination);
    } catch (e) {
      throw Exception('Failed to get wishlist: $e');
    }
  }

  // Check if item is in wishlist
  static Future<bool> isInWishlist(int item_id) async {
    try {
      final response = await ApiService.get('/wishlist/check/$item_id');
      final responseData = jsonDecode(response.body);
      return responseData['data']['in_wishlist'] as bool;
    } catch (e) {
      throw Exception('Failed to check wishlist status: $e');
    }
  }

  // Get wishlist count
  static Future<int> getWishlistCount() async {
    try {
      final response = await ApiService.get('/wishlist/count');
      final responseData = jsonDecode(response.body);
      return responseData['data']['count'] as int;
    } catch (e) {
      throw Exception('Failed to get wishlist count: $e');
    }
  }

  // Clear wishlist
  static Future<int> clearWishlist() async {
    try {
      final response = await ApiService.delete('/wishlist');
      final responseData = jsonDecode(response.body);
      return responseData['data']['deleted_count'] as int;
    } catch (e) {
      throw Exception('Failed to clear wishlist: $e');
    }
  }
}