import 'package:ecomace_app/models/categories_model.dart';
import 'package:ecomace_app/models/product_model.dart';

class HomeDataModel {
  const HomeDataModel({
    required this.categories,
    required this.featuredProducts,
  });

  final List<CategoryModel> categories;
  final List<ProductModel> featuredProducts;

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    return HomeDataModel(
      categories: (json['categories'] as List<dynamic>)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      featuredProducts: (json['featured_products'] as List<dynamic>)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categories': categories.map((e) => e.toJson()).toList(),
      'featured_products': featuredProducts.map((e) => e.toJson()).toList(),
    };
  }
}
