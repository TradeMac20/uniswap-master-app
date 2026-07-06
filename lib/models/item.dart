import 'package:json_annotation/json_annotation.dart';

part 'item.g.dart';

@JsonSerializable()
class Item {
  @JsonKey(name: 'item_id')
  final int? item_id;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'item_name')
  final String? item_name;
  @JsonKey(name: 'category_id')
  final int? category_id;
  @JsonKey(name: 'item_price')
  final String? item_price;
  @JsonKey(name: 'is_for_donation')
  final bool? is_for_donation;
  final String? status;
  final String? condition;
  @JsonKey(name: 'image_url')
  final String? image_url;
  final String? description;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  // Additional fields from joins
  @JsonKey(name: 'category_name')
  final String? category_name;
  @JsonKey(name: 'seller_name')
  final String? seller_name;
  @JsonKey(name: 'seller_email')
  final String? seller_email;

  Item({
    this.item_id,
    this.userId,
    this.item_name,
    this.category_id,
    this.item_price,
    this.is_for_donation,
    this.status,
    this.condition,
    this.image_url,
    this.description,
    this.createdAt,
    this.category_name,
    this.seller_name,
    this.seller_email,
  });

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);
  Map<String, dynamic> toJson() => _$ItemToJson(this);

  // Get public item data
  Map<String, dynamic> getPublicData() {
    return {
      'item_id': item_id,
      'user_id': userId, // Include user_id for messaging functionality
      'item_name': item_name,
      'category_id': category_id,
      'category_name': category_name,
      'item_price': item_price,
      'is_for_donation': is_for_donation,
      'status': status,
      'condition': condition,
      'image_url': image_url,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
      'seller_name': seller_name,
    };
  }

  // Get full item data
  Map<String, dynamic> getFullData() {
    return {
      'item_id': item_id,
      'user_id': userId,
      'item_name': item_name,
      'category_id': category_id,
      'category_name': category_name,
      'item_price': item_price,
      'is_for_donation': is_for_donation,
      'status': status,
      'image_url': image_url,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
      'seller_name': seller_name,
      'seller_email': seller_email,
    };
  }

  // Check if item is available
  bool get isAvailable => status == 'available';

  // Check if item is for donation
  bool get isDonation => is_for_donation == true;

  // Get formatted price
  String get formattedPrice {
    if (isDonation) return 'Free';
    if (item_price != null && item_price!.isNotEmpty) {
      return 'GHs $item_price';
    }
    return 'N/A';
  }
}