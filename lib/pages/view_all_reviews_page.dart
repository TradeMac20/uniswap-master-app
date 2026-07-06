import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/item.dart';
import '../services/reviews_service.dart';

class ViewAllReviewsPage extends StatefulWidget {
  final Item item;

  const ViewAllReviewsPage({super.key, required this.item});

  @override
  State<ViewAllReviewsPage> createState() => _ViewAllReviewsPageState();
}

class _ViewAllReviewsPageState extends State<ViewAllReviewsPage> {
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  final int _pageSize = 10;
  bool _hasMore = true;
  Map<String, dynamic>? _reviewStats;

  @override
  void initState() {
    super.initState();
    _loadReviews();
    _loadReviewStats();
  }

  Future<void> _loadReviews({bool loadMore = false}) async {
    if (loadMore && !_hasMore) return;

    setState(() {
      if (loadMore) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _currentPage = 1;
      }
    });

    try {
      final reviews = await ReviewsService.getItemReviews(
        widget.item.item_id!,
        page: loadMore ? _currentPage + 1 : 1,
        limit: _pageSize,
      );

      setState(() {
        if (loadMore) {
          _reviews.addAll(reviews);
          _currentPage++;
        } else {
          _reviews = reviews;
        }
        _hasMore = reviews.length == _pageSize;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load reviews: $e')),
        );
      }
    }
  }

  Future<void> _loadReviewStats() async {
    try {
      final stats = await ReviewsService.getItemReviewStats(widget.item.item_id!);
      setState(() {
        _reviewStats = stats;
      });
    } catch (e) {
      // Stats are optional, don't show error
      debugPrint('Failed to load review stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF264653),
        foregroundColor: Colors.white,
        title: const Text('All Reviews'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Item Header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                        ),
                        child: widget.item.image_url != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  widget.item.image_url!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(Icons.inventory_2, size: 30);
                                  },
                                ),
                              )
                            : const Icon(Icons.inventory_2, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item.item_name ?? 'Unknown Item',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.item.formattedPrice,
                              style: const TextStyle(
                                color: Color(0xFF264653),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Review Stats
                if (_reviewStats != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        // Average Rating
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 24),
                            const SizedBox(width: 4),
                            Text(
                              (_reviewStats!['average_rating'] as num?)?.toStringAsFixed(1) ?? '0.0',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF264653),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        // Total Reviews
                        Text(
                          '${_reviewStats!['total_reviews'] ?? 0} reviews',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const Spacer(),
                        // Rating Distribution (simplified)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [5, 4, 3, 2, 1].map((rating) {
                            final count = _reviewStats!['rating_${rating}_count'] as int? ?? 0;
                            final total = _reviewStats!['total_reviews'] as int? ?? 1;
                            final percentage = total > 0 ? (count / total) : 0.0;

                            return Row(
                              children: [
                                Text(
                                  '$rating',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const Icon(Icons.star, size: 12, color: Colors.amber),
                                const SizedBox(width: 4),
                                SizedBox(
                                  width: 60,
                                  child: LinearProgressIndicator(
                                    value: percentage,
                                    backgroundColor: Colors.grey[300],
                                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$count',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                // Reviews List
                Expanded(
                  child: _reviews.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.reviews_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No reviews yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Be the first to review this item!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _reviews.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _reviews.length) {
                              // Load More Button
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: ElevatedButton(
                                    onPressed: _isLoadingMore ? null : () => _loadReviews(loadMore: true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF264653),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    ),
                                    child: _isLoadingMore
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : const Text('Load More Reviews'),
                                  ),
                                ),
                              );
                            }

                            final review = _reviews[index];
                            return _ReviewCard(review: review);
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final rating = review['rating'] as int? ?? 0;
    final comment = review['comment'] as String? ?? '';
    final reviewerName = review['reviewer_name'] as String? ?? 'Anonymous';
    final createdAt = review['created_at'] as String?;
    final reviewerAvatar = review['reviewer_avatar'] as String?;

    DateTime? reviewDate;
    if (createdAt != null) {
      try {
        reviewDate = DateTime.parse(createdAt);
      } catch (e) {
        // Invalid date format
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reviewer Info and Rating
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF264653),
                backgroundImage: reviewerAvatar != null ? NetworkImage(reviewerAvatar) : null,
                child: reviewerAvatar == null
                    ? Text(
                        reviewerName.isNotEmpty ? reviewerName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reviewerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    if (reviewDate != null)
                      Text(
                        _formatDate(reviewDate),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
              // Star Rating
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    size: 16,
                    color: index < rating ? Colors.amber : Colors.grey[300],
                  );
                }),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Review Comment
          if (comment.isNotEmpty)
            Text(
              comment,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF616161),
                height: 1.4,
              ),
            ),

          // Helpful/Report Actions
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () {
                  // TODO: Mark as helpful
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Marked as helpful!')),
                  );
                },
                icon: const Icon(Icons.thumb_up_outlined, size: 16),
                label: const Text('Helpful'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () {
                  // TODO: Report review
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Review reported')),
                  );
                },
                icon: const Icon(Icons.flag_outlined, size: 16),
                label: const Text('Report'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[600],
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    }
  }
}