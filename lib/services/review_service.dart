import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/review_model.dart';

class ReviewService {
  const ReviewService(this._apiClient);

  final ApiClient _apiClient;

  Future<ReviewListResult> getReviews(int productId, {int page = 1}) async {
    try {
      final response = await _apiClient.dio.get(
        '/products/$productId/reviews',
        queryParameters: {'page': page},
      );
      return ReviewListResult.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapError(e, 'Failed to load reviews');
    }
  }

  /// បង្កើត ឬ update review (backend ប្រើ updateOrCreate)
  Future<({ReviewModel review, double averageRating})> submitReview(
    int productId, {
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        'products/$productId/reviews',
        data: {'rating': rating, 'comment': comment},
      );
      final data = response.data as Map<String, dynamic>;
      return (
        review: ReviewModel.fromJson(data['review'] as Map<String, dynamic>),
        averageRating: (data['average_rating'] as num).toDouble(),
      );
    } on DioException catch (e) {
      throw _mapError(e, 'Failed to submit review');
    }
  }

  Future<double> deleteReview(int reviewId) async {
    try {
      final response = await _apiClient.dio.delete('/reviews/$reviewId');
      final data = response.data as Map<String, dynamic>;
      return (data['average_rating'] as num).toDouble();
    } on DioException catch (e) {
      throw _mapError(e, 'Failed to delete review');
    }
  }

  ReviewException _mapError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    if (status == 401 || status == 403) {
      return const ReviewException(
        'Session expired. Please log in again.',
        isAuthError: true,
      );
    }
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['errors'] != null) {
      final errors = data['errors'] as Map<String, dynamic>;
      final firstError = errors.values.first;
      final message = firstError is List ? firstError.first : firstError;
      return ReviewException(message.toString());
    }
    final message = data is Map<String, dynamic>
        ? (data['message'] as String? ?? fallback)
        : (e.message ?? fallback);
    return ReviewException(message);
  }
}

class ReviewException implements Exception {
  const ReviewException(this.message, {this.isAuthError = false});

  final String message;
  final bool isAuthError;

  @override
  String toString() => message;
}
