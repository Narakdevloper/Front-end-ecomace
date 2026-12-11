import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/review_model.dart';
import 'package:ecomace_app/services/review_service.dart';
import 'package:flutter/foundation.dart';

class ReviewProvider extends ChangeNotifier {
  ReviewProvider(ApiClient apiClient)
    : _reviewService = ReviewService(apiClient);

  final ReviewService _reviewService;

  final Map<int, List<ReviewModel>> _reviewsByProduct = {};
  final Map<int, double> _averageRatingByProduct = {};
  final Map<int, int> _reviewsCountByProduct = {};

  // ✅ per-product loading/fetched tracking - ជៀសវាង global flag ច្របូកច្របល់
  final Set<int> _loadingProductIds = {};
  final Set<int> _fetchedProductIds = {};

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  List<ReviewModel> reviewsFor(int productId) =>
      List.unmodifiable(_reviewsByProduct[productId] ?? const []);

  double averageRatingFor(int productId) =>
      _averageRatingByProduct[productId] ?? 0;

  int reviewsCountFor(int productId) => _reviewsCountByProduct[productId] ?? 0;

  /// ✅ true តែពេល product នេះកំពុង fetch ប៉ុណ្ណោះ (មិនប៉ះពាល់ card ដទៃ)
  bool isLoadingFor(int productId) => _loadingProductIds.contains(productId);

  /// ✅ true ពេល fetch ចប់រួច (ជោគជ័យ ឬបរាជ័យ) សម្រាប់ product នេះ
  bool hasFetchedFor(int productId) => _fetchedProductIds.contains(productId);

  void clearError() => _errorMessage = null;

  Future<void> fetchReviews(int productId) async {
    if (_loadingProductIds.contains(productId))
      return; // ✅ ជៀសវាង duplicate call

    _loadingProductIds.add(productId);
    notifyListeners();

    try {
      final result = await _reviewService.getReviews(productId);
      _reviewsByProduct[productId] = result.reviews;
      _averageRatingByProduct[productId] = result.averageRating;
      _reviewsCountByProduct[productId] = result.reviewsCount;
    } on ReviewException catch (e) {
      _errorMessage = e.message;
      debugPrint('❌ ReviewException in fetchReviews($productId): ${e.message}');
    } catch (e, stack) {
      _errorMessage = 'Unexpected error: $e';
      debugPrint('❌ Unexpected error in fetchReviews($productId): $e');
      debugPrint('Stack trace: $stack');
    } finally {
      _loadingProductIds.remove(productId);
      _fetchedProductIds.add(productId);
      notifyListeners();
    }
  }

  Future<bool> submitReview(
    int productId, {
    required int rating,
    String? comment,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _reviewService.submitReview(
        productId,
        rating: rating,
        comment: comment,
      );

      final existing = _reviewsByProduct[productId] ?? [];
      final withoutOld = existing
          .where((r) => r.userId != result.review.userId)
          .toList();

      _reviewsByProduct[productId] = [result.review, ...withoutOld];
      _averageRatingByProduct[productId] = result.averageRating;
      _reviewsCountByProduct[productId] = withoutOld.length + 1;

      _isSubmitting = false;
      notifyListeners();
      return true;
    } on ReviewException catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (e, stack) {
      _errorMessage = 'Unexpected error: $e';
      debugPrint('❌ Unexpected error in submitReview: $e');
      debugPrint('Stack trace: $stack');
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReview(int productId, int reviewId) async {
    try {
      final newAverage = await _reviewService.deleteReview(reviewId);

      final existing = _reviewsByProduct[productId] ?? [];
      _reviewsByProduct[productId] = existing
          .where((r) => r.id != reviewId)
          .toList();
      _averageRatingByProduct[productId] = newAverage;
      _reviewsCountByProduct[productId] =
          (_reviewsCountByProduct[productId] ?? 1) - 1;

      notifyListeners();
      return true;
    } on ReviewException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e, stack) {
      _errorMessage = 'Unexpected error: $e';
      debugPrint('❌ Unexpected error in deleteReview: $e');
      debugPrint('Stack trace: $stack');
      notifyListeners();
      return false;
    }
  }
}
