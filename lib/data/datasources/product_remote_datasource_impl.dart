import 'package:dio/dio.dart';
import 'package:fake_store/core/error/exceptions.dart';
import 'package:fake_store/data/models/product_model.dart';
import 'product_remote_datasource.dart';

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;
  static const String baseUrl = 'https://fakestoreapi.com';

  ProductRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final response = await dio.get('$baseUrl/products');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw const ServerException('Failed to fetch products');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Network connection failed');
      } else {
        throw ServerException('Server error: ${e.message}');
      }
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await dio.get('$baseUrl/products/$id');
      
      if (response.statusCode == 200) {
        return ProductModel.fromJson(response.data);
      } else {
        throw const ServerException('Failed to fetch product');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Network connection failed');
      } else {
        throw ServerException('Server error: ${e.message}');
      }
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await dio.get('$baseUrl/products/categories');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.cast<String>();
      } else {
        throw const ServerException('Failed to fetch categories');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Network connection failed');
      } else {
        throw ServerException('Server error: ${e.message}');
      }
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    print('API CALL: Fetching products for category: $category');
    print('API URL: $baseUrl/products/category/$category');
    
    try {
      final response = await dio.get('$baseUrl/products/category/$category');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        print('API SUCCESS: Retrieved ${data.length} products for category: $category');
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        print('API ERROR: Status ${response.statusCode} for category: $category');
        throw ServerException('Failed to fetch products for category: $category');
      }
    } on DioException catch (e) {
      print('NETWORK ERROR: ${e.message} for category: $category');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Network connection failed');
      } else {
        throw ServerException('Server error: ${e.message}');
      }
    } catch (e) {
      print('UNEXPECTED ERROR: $e for category: $category');
      throw ServerException('Unexpected error: $e');
    }
  }
}