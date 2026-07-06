import 'package:flutter/material.dart';
import '../models/wishlist_item.dart';
import '../models/api_response.dart';
import '../services/wishlist_service.dart';

class WishlistProvider with ChangeNotifier {
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = false;
  int _wishlistCount = 0;

  List<WishlistItem> get wishlistItems => _wishlistItems;
  bool get isLoading => _isLoading;
  int get wishlistCount => _wishlistCount;

  // Load user's wishlist
  Future<void> loadWishlist({int page = 1, int limit = 20}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await WishlistService.getUserWishlist(page: page, limit: limit);
      if (page == 1) {
        _wishlistItems = result.items;
      } else {
        _wishlistItems.addAll(result.items);
      }
      await _updateWishlistCount();
    } catch (e) {
      debugPrint('Error loading wishlist: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add item to wishlist
  Future<bool> addToWishlist(int item_id) async {
    try {
      final wishlistItem = await WishlistService.addToWishlist(item_id);
      _wishlistItems.insert(0, wishlistItem);
      await _updateWishlistCount();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding to wishlist: $e');
      return false;
    }
  }

  // Remove item from wishlist
  Future<bool> removeFromWishlist(int item_id) async {
    try {
      await WishlistService.removeFromWishlist(item_id);
      _wishlistItems.removeWhere((item) => item.item_id == item_id);
      await _updateWishlistCount();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error removing from wishlist: $e');
      return false;
    }
  }

  // Check if item is in wishlist
  Future<bool> isItemInWishlist(int item_id) async {
    try {
      return await WishlistService.isInWishlist(item_id);
    } catch (e) {
      debugPrint('Error checking wishlist status: $e');
      return false;
    }
  }

  // Clear wishlist
  Future<bool> clearWishlist() async {
    try {
      final deletedCount = await WishlistService.clearWishlist();
      _wishlistItems.clear();
      _wishlistCount = 0;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error clearing wishlist: $e');
      return false;
    }
  }

  // Update wishlist count
  Future<void> _updateWishlistCount() async {
    try {
      _wishlistCount = await WishlistService.getWishlistCount();
    } catch (e) {
      debugPrint('Error updating wishlist count: $e');
    }
  }

  // Refresh wishlist count
  Future<void> refreshWishlistCount() async {
    await _updateWishlistCount();
    notifyListeners();
  }

  // Toggle item in wishlist (add if not present, remove if present)
  Future<bool> toggleWishlistItem(int item_id) async {
    final isInWishlist = await isItemInWishlist(item_id);
    if (isInWishlist) {
      return await removeFromWishlist(item_id);
    } else {
      return await addToWishlist(item_id);
    }
  }
}