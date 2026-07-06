import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/category.dart' as models;
import 'api_service.dart';

class CategoriesService {
  // Get all categories
  static Future<List<models.Category>> getAllCategories() async {
    try {
      debugPrint('CategoriesService: Fetching all categories');
      final response = await ApiService.get('/categories');
      final responseData = jsonDecode(response.body);
      debugPrint('CategoriesService: Raw response: $responseData');

      // Handle nested response structure
      final categoriesData = responseData['data']?['categories'] ?? responseData;
      final categories = (categoriesData as List<dynamic>?)
          ?.map((category) => models.Category.fromJson(category))
          .toList() ?? [];
      debugPrint('CategoriesService: Parsed ${categories.length} categories');
      return categories;
    } catch (e) {
      debugPrint('CategoriesService: Error getting categories: $e');
      throw Exception('Failed to get categories: $e');
    }
  }

  // Get categories with item counts
  static Future<List<Map<String, dynamic>>> getCategoriesWithCounts() async {
    try {
      final response = await ApiService.get('/categories/with-counts');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final categoriesData = responseData['data']?['categories'] ?? responseData;
      return (categoriesData as List<dynamic>?)
          ?.map((category) => category as Map<String, dynamic>)
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to get categories with counts: $e');
    }
  }

  // Get popular categories
  static Future<List<models.Category>> getPopularCategories({int limit = 5}) async {
    try {
      final response = await ApiService.get('/categories/popular?limit=$limit');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final categoriesData = responseData['data']?['categories'] ?? responseData;
      return (categoriesData as List<dynamic>?)
          ?.map((category) => models.Category.fromJson(category))
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to get popular categories: $e');
    }
  }

  // Search categories
  static Future<List<models.Category>> searchCategories(String query) async {
    try {
      final response = await ApiService.get('/categories/search?q=$query');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final categoriesData = responseData['data']?['categories'] ?? responseData;
      return (categoriesData as List<dynamic>?)
          ?.map((category) => models.Category.fromJson(category))
          .toList() ?? [];
    } catch (e) {
      throw Exception('Failed to search categories: $e');
    }
  }

  // Get category by ID
  static Future<models.Category> getCategoryById(int category_id) async {
    try {
      final response = await ApiService.get('/categories/$category_id');
      final responseData = jsonDecode(response.body);

      // Handle nested response structure
      final categoryData = responseData['data']?['category'] ?? responseData;
      return models.Category.fromJson(categoryData);
    } catch (e) {
      throw Exception('Failed to get category: $e');
    }
  }
}