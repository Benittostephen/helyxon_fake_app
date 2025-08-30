import 'package:fake_store/core/error/exceptions.dart';
import 'package:fake_store/data/models/product_model.dart';
import 'package:hive/hive.dart';
import 'product_local_datasource.dart';

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  static const String productsBoxName = 'products';
  static const String categoriesBoxName = 'categories';

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final box = Hive.box<ProductModel>(productsBoxName);
      return box.values.toList();
    } catch (e) {
      throw CacheException('Failed to get cached products: $e');
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final box = Hive.box<ProductModel>(productsBoxName);
      await box.clear();
      for (int i = 0; i < products.length; i++) {
        await box.put(i, products[i]);
      }
    } catch (e) {
      throw CacheException('Failed to cache products: $e');
    }
  }

  @override
  Future<ProductModel> getCachedProduct(int id) async {
    try {
      final box = Hive.box<ProductModel>(productsBoxName);
      final products = box.values.toList();
      final product = products.firstWhere(
        (product) => product.id == id,
        orElse: () => throw const CacheException('Product not found in cache'),
      );
      return product;
    } catch (e) {
      throw CacheException('Failed to get cached product: $e');
    }
  }

  @override
  Future<List<String>> getCachedCategories() async {
    try {
      final box = Hive.box<List<String>>(categoriesBoxName);
      return box.get('categories', defaultValue: <String>[]) ?? <String>[];
    } catch (e) {
      throw CacheException('Failed to get cached categories: $e');
    }
  }

  @override
  Future<void> cacheCategories(List<String> categories) async {
    try {
      final box = Hive.box<List<String>>(categoriesBoxName);
      await box.put('categories', categories);
    } catch (e) {
      throw CacheException('Failed to cache categories: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final productsBox = Hive.box<ProductModel>(productsBoxName);
      final categoriesBox = Hive.box<List<String>>(categoriesBoxName);
      await productsBox.clear();
      await categoriesBox.clear();
    } catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }
}
