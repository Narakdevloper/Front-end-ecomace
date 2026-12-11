import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/home_data_model.dart';

class ProductService {
  ProductService(this._apiClient);

  final ApiClient _apiClient;

  Future<HomeDataModel> fetchProducts() async {
    try {
      final response = await _apiClient.dio.get('products');
      return HomeDataModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map<String, dynamic>
          ? (data['message'] as String? ?? 'Failed to load home data')
          : (e.message ?? 'Failed to load home data');
      throw HomeException(message);
    }
  }
}

class HomeException implements Exception {
  const HomeException(this.message);

  final String message;

  @override
  String toString() => message;
}
