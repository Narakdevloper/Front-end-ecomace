class ReviewUser {
  const ReviewUser({required this.id, required this.name});

  final int id;
  final String name;

  factory ReviewUser.fromJson(Map<String, dynamic> json) {
    return ReviewUser(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Unknown',
    );
  }
}

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.user,
  });

  final int id;
  final int productId;
  final int userId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final ReviewUser? user;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      userId: json['user_id'] as int,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      user: json['user'] != null
          ? ReviewUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Response wrapper សម្រាប់ GET /products/{id}/reviews
class ReviewListResult {
  const ReviewListResult({
    required this.reviews,
    required this.averageRating,
    required this.reviewsCount,
    required this.currentPage,
    required this.lastPage,
  });

  final List<ReviewModel> reviews;
  final double averageRating;
  final int reviewsCount;
  final int currentPage;
  final int lastPage;

  factory ReviewListResult.fromJson(Map<String, dynamic> json) {
    return ReviewListResult(
      reviews: (json['reviews'] as List<dynamic>)
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      averageRating: (json['average_rating'] as num).toDouble(),
      reviewsCount: json['reviews_count'] as int,
      currentPage: json['current_page'] as int,
      lastPage: json['last_page'] as int,
    );
  }
}
