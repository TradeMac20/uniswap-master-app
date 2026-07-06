part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
      reviewId: json['review_id'] as int?,
      item_id: json['item_id'] as int?,
      reviewerId: json['reviewer_id'] as int?,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      reviewerName: json['reviewer_name'] as String?,
    );

Map<String, dynamic> _$ReviewToJson(Review instance) => <String, dynamic>{
      'review_id': instance.reviewId,
      'item_id': instance.item_id,
      'reviewer_id': instance.reviewerId,
      'rating': instance.rating,
      'comment': instance.comment,
      'created_at': instance.createdAt?.toIso8601String(),
      'reviewer_name': instance.reviewerName,
    };

ReviewStats _$ReviewStatsFromJson(Map<String, dynamic> json) => ReviewStats(
      totalReviews: json['total_reviews'] as int,
      averageRating: json['average_rating'] as String,
      ratingDistribution: json['rating_distribution'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$ReviewStatsToJson(ReviewStats instance) => <String, dynamic>{
      'total_reviews': instance.totalReviews,
      'average_rating': instance.averageRating,
      'rating_distribution': instance.ratingDistribution,
    };