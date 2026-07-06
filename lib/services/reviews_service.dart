import 'dart:convert';
import 'api_service.dart';

class ReviewsService {
  // Add a new review
  static Future<void> addReview({
    required int itemId,
    required dynamic userId,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await ApiService.post(
        '/reviews',
        body: {
          'item_id': itemId,
          'reviewer_id': userId,
          'rating': rating,
          'comment': comment,
        },
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] != 'success') {
        throw Exception(responseData['message'] ?? 'Failed to add review');
      }
    } catch (e) {
      throw Exception('Failed to add review: $e');
    }
  }

  // Get reviews for an item (alias for getItemReviews)
  static Future<List<Map<String, dynamic>>> getReviewsByItem(int itemId, {
    int page = 1,
    int limit = 10,
  }) async {
    return getItemReviews(itemId, page: page, limit: limit);
  }

  // Get reviews for an item
  static Future<List<Map<String, dynamic>>> getItemReviews(int itemId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await ApiService.get(
        '/reviews/item/$itemId?page=$page&limit=$limit',
        includeAuth: false, // Public endpoint, no auth required
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        final reviews = responseData['data']['reviews'] as List<dynamic>? ?? [];
        return reviews.map((review) => review as Map<String, dynamic>).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch reviews');
      }
    } catch (e) {
      throw Exception('Failed to fetch reviews: $e');
    }
  }

  // Get user's reviews
  static Future<List<Map<String, dynamic>>> getUserReviews(dynamic userId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await ApiService.get(
        '/reviews/user/$userId?page=$page&limit=$limit',
        includeAuth: false, // Public endpoint, no auth required
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        final reviews = responseData['data']['reviews'] as List<dynamic>? ?? [];
        return reviews.map((review) => review as Map<String, dynamic>).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch user reviews');
      }
    } catch (e) {
      throw Exception('Failed to fetch user reviews: $e');
    }
  }

  // Update a review
  static Future<void> updateReview({
    required int reviewId,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await ApiService.put(
        '/reviews/$reviewId',
        body: {
          'rating': rating,
          'comment': comment,
        },
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] != 'success') {
        throw Exception(responseData['message'] ?? 'Failed to update review');
      }
    } catch (e) {
      throw Exception('Failed to update review: $e');
    }
  }

  // Delete a review
  static Future<void> deleteReview(int reviewId) async {
    try {
      final response = await ApiService.delete('/reviews/$reviewId');

      final responseData = jsonDecode(response.body);

      if (responseData['status'] != 'success') {
        throw Exception(responseData['message'] ?? 'Failed to delete review');
      }
    } catch (e) {
      throw Exception('Failed to delete review: $e');
    }
  }

  // Get review statistics for an item
  static Future<Map<String, dynamic>> getItemReviewStats(int itemId) async {
    try {
      final response = await ApiService.get(
        '/reviews/item/$itemId/stats',
        includeAuth: false, // Public endpoint, no auth required
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        return responseData['data']['stats'] as Map<String, dynamic>;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to fetch review stats');
      }
    } catch (e) {
      // Don't wrap the exception again, just rethrow the original error
      rethrow;
    }
  }

  // Check if user has reviewed an item
  static Future<bool> hasUserReviewedItem(int itemId) async {
    try {
      final response = await ApiService.get(
        '/reviews/check/$itemId',
        includeAuth: false, // Public check, no auth required
      );

      final responseData = jsonDecode(response.body);

      if (responseData['status'] == 'success') {
        return responseData['data']['hasReviewed'] as bool;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // Create a new review (alias for addReview)
  static Future<void> createReview({
    required int itemId,
    required dynamic userId,
    required int rating,
    required String comment,
  }) async {
    return addReview(
      itemId: itemId,
      userId: userId,
      rating: rating,
      comment: comment,
    );
  }
}