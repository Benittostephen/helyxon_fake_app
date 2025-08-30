import 'package:fake_store/data/models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();

  Future<void> cacheProducts(List<ProductModel> products);

  Future<ProductModel> getCachedProduct(int id);

  Future<List<String>> getCachedCategories();

  Future<void> cacheCategories(List<String> categories);

  Future<void> clearCache();
}
