import 'package:json_annotation/json_annotation.dart';

part 'review.g.dart';

@JsonSerializable()
class Review {
  @JsonKey(name: 'review_id')
  final int? reviewId;
  @JsonKey(name: 'item_id')
  final int? item_id;
  @JsonKey(name: 'reviewer_id')
  final int? reviewerId;
  final int rating;
  final String? comment;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'reviewer_name')
  final String? reviewerName;

  Review({
    this.reviewId,
    this.item_id,
    this.reviewerId,
    required this.rating,
    this.comment,
    this.createdAt,
    this.reviewerName,
  });

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewToJson(this);

  // Get formatted rating display
  String get ratingDisplay => '$rating ★';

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

  // Get star rating as list of booleans
  List<bool> get starRating {
    return List.generate(5, (index) => index < rating);
  }
}

@JsonSerializable()
class ReviewStats {
  final int totalReviews;
  final String averageRating;
  final Map<String, dynamic> ratingDistribution;

  ReviewStats({
    required this.totalReviews,
    required this.averageRating,
    required this.ratingDistribution,
  });

  factory ReviewStats.fromJson(Map<String, dynamic> json) => _$ReviewStatsFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewStatsToJson(this);

  // Get formatted average rating
  double get averageRatingValue => double.tryParse(averageRating) ?? 0.0;

  // Get rating distribution as map
  Map<int, int> get ratingDistributionMap {
    return {
      5: ratingDistribution['5'] ?? 0,
      4: ratingDistribution['4'] ?? 0,
      3: ratingDistribution['3'] ?? 0,
      2: ratingDistribution['2'] ?? 0,
      1: ratingDistribution['1'] ?? 0,
    };
  }

  // Get percentage for each rating
  Map<int, double> getRatingPercentages() {
    if (totalReviews == 0) return {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};

    return ratingDistributionMap.map((key, value) =>
        MapEntry(key, (value / totalReviews) * 100));
  }
}