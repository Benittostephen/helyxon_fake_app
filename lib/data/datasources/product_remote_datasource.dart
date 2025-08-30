import 'package:fake_store/data/models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getAllProducts();

  Future<ProductModel> getProductById(int id);

  Future<List<String>> getCategories();

  Future<List<ProductModel>> getProductsByCategory(String category);
}
