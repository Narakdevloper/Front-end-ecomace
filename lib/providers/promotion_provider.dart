import 'package:ecomace_app/services/product/promotion_service.dart';
import 'package:flutter/foundation.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/promotion_model.dart';

enum PromotionStatus { initial, loading, loaded, error }

class PromotionProvider extends ChangeNotifier {
  PromotionProvider(ApiClient apiClient)
    : _promotionService = PromotionService(apiClient);

  final PromotionService _promotionService;

  PromotionStatus _status = PromotionStatus.initial;
  PromotionStatus get status => _status;

  List<PromotionModel> _promotions = [];
  List<PromotionModel> get promotions => _promotions;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPromotions() async {
    _status = PromotionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _promotions = await _promotionService.getPromotions();
      _status = PromotionStatus.loaded;
      notifyListeners();
    } on PromotionException catch (e) {
      _errorMessage = e.message;
      _status = PromotionStatus.error;
      notifyListeners();
    }
  }
}
