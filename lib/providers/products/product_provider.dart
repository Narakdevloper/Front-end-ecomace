import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/home_data_model.dart';
import 'package:ecomace_app/services/product/product_service.dart';
import 'package:material_ui/material_ui.dart';

enum ProductStatus { initial, loading, loaded, error }

class ProductProvider extends ChangeNotifier {
  ProductProvider(ApiClient apiClient)
    : _productService = ProductService(apiClient);

  final ProductService _productService;

  ProductStatus _status = ProductStatus.initial;
  ProductStatus get status => _status;

  HomeDataModel? _data;
  HomeDataModel? get data => _data;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProducts() async {
    _status = ProductStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _productService.fetchProducts();
      _status = ProductStatus.loaded;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _status = ProductStatus.error;
      notifyListeners();
    }
  }
}
