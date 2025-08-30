import 'package:dartz/dartz.dart';
import 'package:fake_store/core/error/exceptions.dart';
import 'package:fake_store/core/error/failures.dart';
import 'package:fake_store/core/network/network_info.dart';
import 'package:fake_store/data/datasources/product_local_datasource.dart';
import 'package:fake_store/data/datasources/product_remote_datasource.dart';
import 'package:fake_store/domain/entities/product.dart';
import 'package:fake_store/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Product>>> getAllProducts() async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getAllProducts();
        await localDataSource.cacheProducts(products);
        return Right(products);
      } on ServerException catch (e) {
        try {
          final cachedProducts = await localDataSource.getCachedProducts();
          if (cachedProducts.isNotEmpty) {
            return Right(cachedProducts);
          }
          return Left(ServerFailure(e.message));
        } on CacheException {
          return Left(ServerFailure(e.message));
        }
      } on NetworkException catch (e) {
        try {
          final cachedProducts = await localDataSource.getCachedProducts();
          if (cachedProducts.isNotEmpty) {
            return Right(cachedProducts);
          }
          return Left(NetworkFailure(e.message));
        } on CacheException {
          return Left(NetworkFailure(e.message));
        }
      }
    } else {
      try {
        final cachedProducts = await localDataSource.getCachedProducts();
        if (cachedProducts.isNotEmpty) {
          return Right(cachedProducts);
        }
        return const Left(NetworkFailure('No internet connection and no cached data available'));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final product = await remoteDataSource.getProductById(id);
        return Right(product);
      } on ServerException catch (e) {
        try {
          final cachedProduct = await localDataSource.getCachedProduct(id);
          return Right(cachedProduct);
        } on CacheException {
          return Left(ServerFailure(e.message));
        }
      } on NetworkException catch (e) {
        try {
          final cachedProduct = await localDataSource.getCachedProduct(id);
          return Right(cachedProduct);
        } on CacheException {
          return Left(NetworkFailure(e.message));
        }
      }
    } else {
      try {
        final cachedProduct = await localDataSource.getCachedProduct(id);
        return Right(cachedProduct);
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      final result = await getAllProducts();
      return result.fold(
        (failure) => Left(failure),
        (products) {
          final filteredProducts = products
              .where((product) =>
                  product.title.toLowerCase().contains(query.toLowerCase()) ||
                  product.description.toLowerCase().contains(query.toLowerCase()) ||
                  product.category.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return Right(filteredProducts);
        },
      );
    } catch (e) {
      return Left(ServerFailure('Failed to search products: $e'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getCategories();
        await localDataSource.cacheCategories(categories);
        return Right(categories);
      } on ServerException catch (e) {
        try {
          final cachedCategories = await localDataSource.getCachedCategories();
          if (cachedCategories.isNotEmpty) {
            return Right(cachedCategories);
          }
          return Left(ServerFailure(e.message));
        } on CacheException {
          return Left(ServerFailure(e.message));
        }
      } on NetworkException catch (e) {
        try {
          final cachedCategories = await localDataSource.getCachedCategories();
          if (cachedCategories.isNotEmpty) {
            return Right(cachedCategories);
          }
          return Left(NetworkFailure(e.message));
        } on CacheException {
          return Left(NetworkFailure(e.message));
        }
      }
    } else {
      try {
        final cachedCategories = await localDataSource.getCachedCategories();
        if (cachedCategories.isNotEmpty) {
          return Right(cachedCategories);
        }
        return const Left(NetworkFailure('No internet connection and no cached categories available'));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<Product>>> getProductsByCategory(String category) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getProductsByCategory(category);
        return Right(products);
      } on ServerException catch (e) {
        try {
          final cachedProducts = await localDataSource.getCachedProducts();
          final filteredProducts = cachedProducts
              .where((product) => product.category.toLowerCase() == category.toLowerCase())
              .toList();
          return Right(filteredProducts);
        } on CacheException {
          return Left(ServerFailure(e.message));
        }
      } on NetworkException catch (e) {
        try {
          final cachedProducts = await localDataSource.getCachedProducts();
          final filteredProducts = cachedProducts
              .where((product) => product.category.toLowerCase() == category.toLowerCase())
              .toList();
          return Right(filteredProducts);
        } on CacheException {
          return Left(NetworkFailure(e.message));
        }
      }
    } else {
      try {
        final cachedProducts = await localDataSource.getCachedProducts();
        final filteredProducts = cachedProducts
            .where((product) => product.category.toLowerCase() == category.toLowerCase())
            .toList();
        return Right(filteredProducts);
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }
}