import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/api_response.dart';
import '../services/items_service.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class ItemsProvider with ChangeNotifier {
  List<Item> _featuredItems = [];
  List<Item> _recentlyViewed = [];
  List<Item> _originalFeaturedItems = []; // Store original unfiltered items
  bool _isLoadingFeatured = false;
  bool _isLoadingRecent = false;

  List<Item> get featuredItems => _featuredItems;
  List<Item> get recentlyViewed => _recentlyViewed;
  bool get isLoadingFeatured => _isLoadingFeatured;
  bool get isLoadingRecent => _isLoadingRecent;

  ItemsProvider() {
    _loadCachedRecentlyViewed();
  }

  Future<void> _loadCachedRecentlyViewed() async {
    try {
      _recentlyViewed = await CacheService.getCachedRecentlyViewed();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cached recently viewed: $e');
    }
  }

  Future<void> loadFeaturedItems() async {
    _isLoadingFeatured = true;
    notifyListeners();

    try {
      _originalFeaturedItems = await ItemsService.getFeaturedItems(limit: 10);
      _featuredItems = List.from(_originalFeaturedItems); // Create a copy for filtering
    } catch (e) {
      _featuredItems = [];
      _originalFeaturedItems = [];
      debugPrint('Error loading featured items: $e');
    } finally {
      _isLoadingFeatured = false;
      notifyListeners();
    }
  }

  Future<void> loadRecentlyViewed() async {
    _isLoadingRecent = true;
    notifyListeners();

    try {
      _recentlyViewed = await ItemsService.getRecentlyViewedItems(limit: 5);
    } catch (e) {
      _recentlyViewed = [];
      debugPrint('Error loading recently viewed: $e');
    } finally {
      _isLoadingRecent = false;
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    try {
      await Future.wait([
        loadFeaturedItems(),
        loadRecentlyViewed(),
      ]);
    } catch (e) {
      // If one operation fails, log the error but don't fail the entire refresh
      // The individual methods already handle their own errors gracefully
      debugPrint('Warning: Some data refresh operations failed: $e');
    }
  }

  void addToRecentlyViewed(Item item) {
    _recentlyViewed.removeWhere((i) => i.item_id == item.item_id);
    _recentlyViewed.insert(0, item);
    if (_recentlyViewed.length > 10) {
      _recentlyViewed = _recentlyViewed.sublist(0, 10);
    }
    // Cache the updated list
    CacheService.cacheRecentlyViewed(_recentlyViewed);
    notifyListeners();
  }

  void filterFeaturedItemsByCategory(String category_name) {
    if (category_name == 'All' || category_name.isEmpty) {
      // Show all items
      _featuredItems = List.from(_originalFeaturedItems);
    } else {
      // Filter items by category name
      _featuredItems = _originalFeaturedItems.where((item) {
        return item.category_name?.toLowerCase() == category_name.toLowerCase();
      }).toList();
    }
    notifyListeners();
  }

  void resetFeaturedItemsFilter() {
    _featuredItems = List.from(_originalFeaturedItems);
    notifyListeners();
  }
}