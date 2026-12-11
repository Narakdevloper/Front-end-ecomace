import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/product_model.dart';

class FavoriteService {
  const FavoriteService(this._apiClient);

  final ApiClient _apiClient;

  Future<bool> toggle(int productId) async {
    try {
      final response = await _apiClient.dio.post('/favorites/$productId');
      final data = response.data as Map<String, dynamic>;
      return data['is_favorite'] as bool;
    } on DioException catch (e) {
      throw _mapError(e, 'Failed to update favorite');
    }
  }

  Future<List<ProductModel>> getFavorites() async {
    try {
      final response = await _apiClient.dio.get('/favorites');
      final data = response.data as Map<String, dynamic>;
      return (data['favorites'] as List<dynamic>)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapError(e, 'Failed to load favorites');
    }
  }

  FavoriteException _mapError(DioException e, String fallback) {
    final status = e.response?.statusCode;
    if (status == 401 || status == 403) {
      return const FavoriteException(
        'Session expired. Please log in again.',
        isAuthError: true,
      );
    }
    final data = e.response?.data;
    final message = data is Map<String, dynamic>
        ? (data['message'] as String? ?? fallback)
        : (e.message ?? fallback);
    return FavoriteException(message);
  }
}

class FavoriteException implements Exception {
  const FavoriteException(this.message, {this.isAuthError = false});

  final String message;
  final bool isAuthError;

  @override
  String toString() => message;
}
