part of 'category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Category _$CategoryFromJson(Map<String, dynamic> json) => Category(
      category_id: (json['category_id'] as num?)?.toInt(),
      category_name: json['category_name'] as String?,
      categoryDescription: json['category_description'] as String?,
    );

Map<String, dynamic> _$CategoryToJson(Category instance) => <String, dynamic>{
      'category_id': instance.category_id,
      'category_name': instance.category_name,
      'category_description': instance.categoryDescription,
    };
