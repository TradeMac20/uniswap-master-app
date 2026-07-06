part of 'cart_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItem _$CartItemFromJson(Map<String, dynamic> json) => CartItem(
      cartId: json['cart_id'] as int?,
      userId: json['user_id'] as int?,
      item_id: json['item_id'] as int?,
      quantity: json['quantity'] as int? ?? 1,
      addedAt: json['added_at'] == null
          ? null
          : DateTime.parse(json['added_at'] as String),
      item_name: json['item_name'] as String?,
      item_price: json['item_price'] as String?,
      image_url: json['image_url'] as String?,
      seller_name: json['seller_name'] as String?,
    );

Map<String, dynamic> _$CartItemToJson(CartItem instance) => <String, dynamic>{
      'cart_id': instance.cartId,
      'user_id': instance.userId,
      'item_id': instance.item_id,
      'quantity': instance.quantity,
      'added_at': instance.addedAt?.toIso8601String(),
      'item_name': instance.item_name,
      'item_price': instance.item_price,
      'image_url': instance.image_url,
      'seller_name': instance.seller_name,
    };