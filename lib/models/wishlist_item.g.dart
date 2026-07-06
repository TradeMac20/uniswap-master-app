part of 'wishlist_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WishlistItem _$WishlistItemFromJson(Map<String, dynamic> json) => WishlistItem(
      wishlistId: json['wishlist_id'] as int?,
      userId: json['user_id'] as int?,
      item_id: json['item_id'] as int?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      item_name: json['item_name'] as String?,
      item_price: json['item_price'] as String?,
      image_url: json['image_url'] as String?,
      seller_name: json['seller_name'] as String?,
    );

Map<String, dynamic> _$WishlistItemToJson(WishlistItem instance) => <String, dynamic>{
      'wishlist_id': instance.wishlistId,
      'user_id': instance.userId,
      'item_id': instance.item_id,
      'created_at': instance.createdAt?.toIso8601String(),
      'item_name': instance.item_name,
      'item_price': instance.item_price,
      'image_url': instance.image_url,
      'seller_name': instance.seller_name,
    };