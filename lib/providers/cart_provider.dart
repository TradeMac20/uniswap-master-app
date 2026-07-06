import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/item.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;

  // Get total number of items in cart
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Get total price of all items in cart
  double get totalPrice => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Get formatted total price
  String get formattedTotalPrice => 'GHS ${totalPrice.toStringAsFixed(2)}';

  // Add item to cart
  void addToCart(Item item, {int quantity = 1}) {
    final existingIndex = _cartItems.indexWhere((cartItem) => cartItem.item_id == item.item_id);

    if (existingIndex >= 0) {
      // Item already in cart, increase quantity
      final existingItem = _cartItems[existingIndex];
      final newQuantity = existingItem.quantity + quantity;
      updateQuantity(existingItem.item_id!, newQuantity);
    } else {
      // Add new item to cart
      final cartItem = CartItem.fromItem(item, quantity: quantity);
      _cartItems.add(cartItem);
      notifyListeners();
    }
  }

  // Remove item from cart
  void removeFromCart(int item_id) {
    _cartItems.removeWhere((item) => item.item_id == item_id);
    notifyListeners();
  }

  // Update quantity of item in cart
  void updateQuantity(int item_id, int quantity) {
    if (quantity <= 0) {
      removeFromCart(item_id);
      return;
    }

    final index = _cartItems.indexWhere((item) => item.item_id == item_id);
    if (index >= 0) {
      final updatedItem = CartItem(
        cartId: _cartItems[index].cartId,
        userId: _cartItems[index].userId,
        item_id: _cartItems[index].item_id,
        quantity: quantity,
        addedAt: _cartItems[index].addedAt,
        item_name: _cartItems[index].item_name,
        item_price: _cartItems[index].item_price,
        image_url: _cartItems[index].image_url,
        seller_name: _cartItems[index].seller_name,
      );
      _cartItems[index] = updatedItem;
      notifyListeners();
    }
  }

  // Increase quantity by 1
  void increaseQuantity(int item_id) {
    final index = _cartItems.indexWhere((item) => item.item_id == item_id);
    if (index >= 0) {
      updateQuantity(item_id, _cartItems[index].quantity + 1);
    }
  }

  // Decrease quantity by 1
  void decreaseQuantity(int item_id) {
    final index = _cartItems.indexWhere((item) => item.item_id == item_id);
    if (index >= 0) {
      updateQuantity(item_id, _cartItems[index].quantity - 1);
    }
  }

  // Check if item is in cart
  bool isInCart(int item_id) {
    return _cartItems.any((item) => item.item_id == item_id);
  }

  // Get quantity of specific item in cart
  int getItemQuantity(int item_id) {
    final item = _cartItems.firstWhere(
      (item) => item.item_id == item_id,
      orElse: () => CartItem(item_id: item_id, quantity: 0),
    );
    return item.quantity;
  }

  // Clear entire cart
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Get cart summary
  Map<String, dynamic> getCartSummary() {
    return {
      'itemCount': itemCount,
      'totalPrice': totalPrice,
      'formattedTotalPrice': formattedTotalPrice,
      'items': _cartItems,
    };
  }

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}