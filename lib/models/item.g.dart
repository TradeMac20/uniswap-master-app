// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Item _$ItemFromJson(Map<String, dynamic> json) => Item(
  item_id: (json['item_id'] as num?)?.toInt(),
  userId: (json['user_id'] as num?)?.toInt(),
  item_name: json['item_name'] as String?,
  category_id: (json['category_id'] as num?)?.toInt(),
  item_price: json['item_price'] as String?,
  is_for_donation: json['is_for_donation'] as bool?,
  status: json['status'] as String?,
  condition: json['condition'] as String?,
  image_url: json['image_url'] as String?,
  description: json['description'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  category_name: json['category_name'] as String?,
  seller_name: json['seller_name'] as String?,
  seller_email: json['seller_email'] as String?,
);

Map<String, dynamic> _$ItemToJson(Item instance) => <String, dynamic>{
  'item_id': instance.item_id,
  'user_id': instance.userId,
  'item_name': instance.item_name,
  'category_id': instance.category_id,
  'item_price': instance.item_price,
  'is_for_donation': instance.is_for_donation,
  'status': instance.status,
  'condition': instance.condition,
  'image_url': instance.image_url,
  'description': instance.description,
  'created_at': instance.createdAt?.toIso8601String(),
  'category_name': instance.category_name,
  'seller_name': instance.seller_name,
  'seller_email': instance.seller_email,
};
