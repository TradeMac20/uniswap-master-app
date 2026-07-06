import 'package:json_annotation/json_annotation.dart';

part 'wishlist_item.g.dart';

@JsonSerializable()
class WishlistItem {
  @JsonKey(name: 'wishlist_id')
  final int? wishlistId;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'item_id')
  final int? item_id;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  // Item details (from joins)
  @JsonKey(name: 'item_name')
  final String? item_name;
  @JsonKey(name: 'item_price')
  final String? item_price;
  @JsonKey(name: 'image_url')
  final String? image_url;
  @JsonKey(name: 'seller_name')
  final String? seller_name;

  WishlistItem({
    this.wishlistId,
    this.userId,
    this.item_id,
    this.createdAt,
    this.item_name,
    this.item_price,
    this.image_url,
    this.seller_name,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) => _$WishlistItemFromJson(json);
  Map<String, dynamic> toJson() => _$WishlistItemToJson(this);

  // Get formatted price
  String get formattedPrice => item_price ?? 'N/A';

  // Get time ago string
  String get timeAgo {
    if (createdAt == null) return '';
    final now = DateTime.now();
    final difference = now.difference(createdAt!);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}