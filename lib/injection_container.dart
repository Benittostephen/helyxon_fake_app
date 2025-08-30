import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/network_info.dart';
import 'data/datasources/network_info_impl.dart';
import 'data/datasources/product_local_datasource.dart';
import 'data/datasources/product_local_datasource_impl.dart';
import 'data/datasources/product_remote_datasource.dart';
import 'data/datasources/product_remote_datasource_impl.dart';
import 'data/models/product_model.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/repositories/product_repository.dart';
import 'domain/usecases/get_all_products.dart';
import 'domain/usecases/get_categories.dart';
import 'domain/usecases/get_product_by_id.dart';
import 'domain/usecases/get_products_by_category.dart';
import 'domain/usecases/search_products.dart';
import 'presentation/bloc/product_bloc.dart';
import 'presentation/bloc/theme_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! Features - Product
  // Bloc
  sl.registerFactory(
    () => ProductBloc(
      getAllProducts: sl(),
      getProductById: sl(),
      searchProducts: sl(),
      getCategories: sl(),
      getProductsByCategory: sl(),
    ),
  );

  sl.registerFactory(
    () => ThemeBloc(sharedPreferences: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetAllProducts(sl()));
  sl.registerLazySingleton(() => GetProductById(sl()));
  sl.registerLazySingleton(() => SearchProducts(sl()));
  sl.registerLazySingleton(() => GetCategories(sl()));
  sl.registerLazySingleton(() => GetProductsByCategory(sl()));

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(),
  );

  //! Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(() => Dio());

  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ProductModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(RatingModelAdapter());
  }

  // Open boxes
  await Hive.openBox<ProductModel>('products');
  await Hive.openBox<List<String>>('categories');
  await Hive.openBox('settings');
}