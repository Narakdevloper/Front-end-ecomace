import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/promotion_model.dart';

class PromotionService {
  const PromotionService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<PromotionModel>> getPromotions() async {
    try {
      final response = await _apiClient.dio.get('promotions');
      final data = response.data as Map<String, dynamic>;
      return (data['promotions'] as List<dynamic>)
          .map((e) => PromotionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map<String, dynamic>
          ? (data['message'] as String? ?? 'Failed to load promotions')
          : (e.message ?? 'Failed to load promotions');
      throw PromotionException(message);
    }
  }
}

class PromotionException implements Exception {
  const PromotionException(this.message);

  final String message;

  @override
  String toString() => message;
}
