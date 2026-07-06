import 'package:json_annotation/json_annotation.dart';
import 'item.dart';

part 'cart_item.g.dart';

@JsonSerializable()
class CartItem {
  @JsonKey(name: 'cart_id')
  final int? cartId;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'item_id')
  final int? item_id;
  final int quantity;
  @JsonKey(name: 'added_at')
  final DateTime? addedAt;

  // Item details (from joins)
  @JsonKey(name: 'item_name')
  final String? item_name;
  @JsonKey(name: 'item_price')
  final String? item_price;
  @JsonKey(name: 'image_url')
  final String? image_url;
  @JsonKey(name: 'seller_name')
  final String? seller_name;

  CartItem({
    this.cartId,
    this.userId,
    this.item_id,
    this.quantity = 1,
    this.addedAt,
    this.item_name,
    this.item_price,
    this.image_url,
    this.seller_name,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
  Map<String, dynamic> toJson() => _$CartItemToJson(this);

  // Get formatted price
  String get formattedPrice => item_price ?? 'N/A';

  // Get total price for this cart item
  double get totalPrice {
    if (item_price == null) return 0.0;
    final price = double.tryParse(item_price!.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
    return price * quantity;
  }

  // Get formatted total price
  String get formattedTotalPrice => 'GHS ${totalPrice.toStringAsFixed(2)}';

  // Create CartItem from Item
  factory CartItem.fromItem(Item item, {int quantity = 1}) {
    return CartItem(
      item_id: item.item_id,
      quantity: quantity,
      item_name: item.item_name,
      item_price: item.item_price,
      image_url: item.image_url,
      seller_name: item.seller_name,
      addedAt: DateTime.now(),
    );
  }

  // Convert CartItem to Item
  Item toItem() {
    return Item(
      item_id: item_id,
      userId: userId,
      item_name: item_name,
      item_price: item_price,
      image_url: image_url,
      seller_name: seller_name,
      status: 'available', // Assume available since it's in cart
    );
  }
}