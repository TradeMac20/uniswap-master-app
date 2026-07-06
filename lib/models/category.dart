import 'package:json_annotation/json_annotation.dart';

part 'category.g.dart';

@JsonSerializable()
class Category {
  @JsonKey(name: 'category_id')
  final int? category_id;
  @JsonKey(name: 'category_name')
  final String? category_name;
  @JsonKey(name: 'category_description')
  final String? categoryDescription;

  Category({
    this.category_id,
    this.category_name,
    this.categoryDescription,
  });

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);

  // Get category data for API responses
  Map<String, dynamic> getData() {
    return {
      'category_id': category_id,
      'category_name': category_name,
      'category_description': categoryDescription,
    };
  }

  // Get public category data
  Map<String, dynamic> getPublicData() {
    return {
      'category_id': category_id,
      'category_name': category_name,
      'category_description': categoryDescription,
    };
  }
}