import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'api_service.dart';

class ItemsService {
  // Get all items with filters and pagination
  static Future<PaginatedResponse<Item>> getItems({
    int? category_id,
    String? minPrice,
    String? maxPrice,
    String? status = 'available',
    bool? is_for_donation,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (category_id != null) queryParams['category_id'] = category_id.toString();
      if (minPrice != null) queryParams['min_price'] = minPrice;
      if (maxPrice != null) queryParams['max_price'] = maxPrice;
      if (status != null) queryParams['status'] = status;
      if (is_for_donation != null) queryParams['is_for_donation'] = is_for_donation.toString();
      if (search != null) queryParams['search'] = search;
      queryParams['page'] = page.toString();
      queryParams['limit'] = limit.toString();

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final endpoint = '/items${queryString.isNotEmpty ? '?$queryString' : ''}';
      debugPrint('ItemsService: Calling endpoint: $endpoint');

      final response = await ApiService.get(endpoint);
      debugPrint('ItemsService: Response status: ${response.statusCode}');

      final responseData = jsonDecode(response.body);
      debugPrint('ItemsService: Raw response data: $responseData');

      // Handle nested response structure
      final data = responseData['data'] as Map<String, dynamic>? ?? responseData;

      // Parse items
      final items = (data['items'] as List<dynamic>?)
          ?.map((item) => Item.fromJson(item))
          .toList() ?? [];

      debugPrint('ItemsService: Parsed ${items.length} items');

      // Parse pagination
      final pagination = PaginationInfo.fromJson(data['pagination'] as Map<String, dynamic>);
      debugPrint('ItemsService: Parsed pagination: ${pagination.toJson()}');

      return PaginatedResponse(items: items, pagination: pagination);
    } catch (e) {
      debugPrint('ItemsService: Error in getItems: $e');
      throw Exception('Failed to get items: $e');
    }
  }

  // Get item by ID
  static Future<Item> getItemById(int item_id) async {
    try {
      final response = await ApiService.get('/items/$item_id');
      final responseData = jsonDecode(response.body);

      return Item.fromJson(responseData);
    } catch (e) {
      throw Exception('Failed to get item: $e');
    }
  }

  // Create new item
  static Future<Item> createItem({
    required int userId,
    required String item_name,
    required int category_id,
    required String item_price,
    bool is_for_donation = false,
    String? condition,
    String? description,
    String? image_url,
    String status = 'available',
  }) async {
    try {
      final response = await ApiService.post(
        '/items',
        body: {
          'user_id': userId,
          'item_name': item_name,
          'category_id': category_id,
          'item_price': item_price,
          'is_for_donation': is_for_donation,
          'condition': condition,
          'description': description,
          'image_url': image_url,
          'status': status,
        },
      );

      final responseData = jsonDecode(response.body);
      return Item.fromJson(responseData);
    } catch (e) {
      throw Exception('Failed to create item: $e');
    }
  }

  // Update item
  static Future<Item> updateItem({
    required int item_id,
    String? item_name,
    int? category_id,
    String? item_price,
    bool? is_for_donation,
    String? status,
    String? description,
    String? image_url,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (item_name != null) updateData['item_name'] = item_name;
      if (category_id != null) updateData['category_id'] = category_id;
      if (item_price != null) updateData['item_price'] = item_price;
      if (is_for_donation != null) updateData['is_for_donation'] = is_for_donation;
      if (status != null) updateData['status'] = status;
      if (description != null) updateData['description'] = description;
      if (image_url != null) updateData['image_url'] = image_url;

      final response = await ApiService.put(
        '/items/$item_id',
        body: updateData,
      );

      final responseData = jsonDecode(response.body);
      return Item.fromJson(responseData);
    } catch (e) {
      throw Exception('Failed to update item: $e');
    }
  }

  // Delete item
  static Future<void> deleteItem(int item_id) async {
    try {
      await ApiService.delete('/items/$item_id');
    } catch (e) {
      throw Exception('Failed to delete item: $e');
    }
  }

  // Mark item as sold
  static Future<Item> markAsSold(int item_id) async {
    try {
      final response = await ApiService.put('/items/$item_id/mark-sold');
      final responseData = jsonDecode(response.body);
      return Item.fromJson(responseData);
    } catch (e) {
      throw Exception('Failed to mark item as sold: $e');
    }
  }

  // Get user's items
  static Future<List<Item>> getUserItems({
    int? userId,
    String? status,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (userId != null) queryParams['user_id'] = userId.toString();
      if (status != null) queryParams['status'] = status;

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final endpoint = '/items/my/items${queryString.isNotEmpty ? '?$queryString' : ''}';
      final response = await ApiService.get(endpoint);

      final responseData = jsonDecode(response.body);

      return (responseData as List<dynamic>?)
          ?.map((item) => Item.fromJson(item))
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to get user items: $e');
    }
  }

  // Get featured/hot deals items
  static Future<List<Item>> getFeaturedItems({int limit = 10}) async {
    try {
      final response = await ApiService.get('/items/featured?limit=$limit');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final itemsData = responseData['data']?['items'] ?? responseData;
      return (itemsData as List<dynamic>?)
          ?.map((item) => Item.fromJson(item))
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to get featured items: $e');
    }
  }

  // Get recently viewed items
  static Future<List<Item>> getRecentlyViewedItems({int limit = 5}) async {
    try {
      final response = await ApiService.get('/items/recently-viewed?limit=$limit');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final itemsData = responseData['data']?['items'] ?? responseData;
      return (itemsData as List<dynamic>?)
          ?.map((item) => Item.fromJson(item))
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to get recently viewed items: $e');
    }
  }

  // Get seller info for an item
  static Future<Map<String, dynamic>> getItemSeller(int itemId) async {
    try {
      final response = await ApiService.get('/items/$itemId/seller');
      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        return responseData['data']['seller'] as Map<String, dynamic>;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to get seller info');
      }
    } catch (e) {
      throw Exception('Failed to get seller info: $e');
    }
  }

  // Search items
  static Future<PaginatedResponse<Item>> searchItems({
    required String query,
    int? category_id,
    String? minPrice,
    String? maxPrice,
    int page = 1,
    int limit = 20,
  }) async {
    return getItems(
      search: query,
      category_id: category_id,
      minPrice: minPrice,
      maxPrice: maxPrice,
      page: page,
      limit: limit,
    );
  }
}