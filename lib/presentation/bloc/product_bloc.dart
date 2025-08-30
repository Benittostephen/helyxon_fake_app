import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_all_products.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/get_product_by_id.dart';
import '../../domain/usecases/get_products_by_category.dart';
import '../../domain/usecases/search_products.dart';
import '../../domain/usecases/usecase.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetAllProducts getAllProducts;
  final GetProductById getProductById;
  final SearchProducts searchProducts;
  final GetCategories getCategories;
  final GetProductsByCategory getProductsByCategory;

  List<Product> _allProducts = [];
  List<String> _categories = [];

  ProductBloc({
    required this.getAllProducts,
    required this.getProductById,
    required this.searchProducts,
    required this.getCategories,
    required this.getProductsByCategory,
  }) : super(const ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<SearchProductsEvent>(_onSearchProducts);
    on<FilterByCategoryEvent>(_onFilterByCategory);
    on<SortProductsEvent>(_onSortProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
  }

  Future<void> _onLoadProducts(LoadProductsEvent event, Emitter<ProductState> emit) async {
    emit(const ProductLoading());

    final result = await getAllProducts(NoParams());

    result.fold(
          (failure) => emit(ProductError(failure.message)),
          (products) {
        _allProducts = products;
        _categoryProducts = products; // Initialize with all products

        // Also load categories
        add(const LoadCategoriesEvent());

        emit(ProductLoaded(
          products: _allProducts,
          filteredProducts: _allProducts,
          categories: ['All', ..._categories],
        ));
      },
    );
  }

  Future<void> _onLoadCategories(LoadCategoriesEvent event, Emitter<ProductState> emit) async {
    final result = await getCategories(NoParams());

    result.fold(
          (failure) {
        // Categories loading failed, keep current state
        // Could add a snackbar message here
      },
          (categories) {
        _categories = categories;
        if (state is ProductLoaded) {
          final currentState = state as ProductLoaded;
          emit(currentState.copyWith(categories: ['All', ...categories]));
        }
      },
    );
  }

  List<Product> _categoryProducts = []; // Store category-specific products

  void _onSearchProducts(SearchProductsEvent event, Emitter<ProductState> emit) {
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;
      
      print('SEARCH DEBUG: Query="${event.query}", Category="${currentState.selectedCategory}"');
      print('SEARCH DEBUG: _allProducts.length=${_allProducts.length}, _categoryProducts.length=${_categoryProducts.length}');
      
      List<Product> baseProducts;
      
      // Determine base products based on selected category
      if (currentState.selectedCategory == 'All') {
        baseProducts = _allProducts;
        print('SEARCH DEBUG: Using _allProducts as base (${baseProducts.length} products)');
      } else {
        // For offline/category scenarios, ensure _categoryProducts is properly set
        if (_categoryProducts.isEmpty && _allProducts.isNotEmpty) {
          // If category products is empty but we have all products, filter locally
          _categoryProducts = _allProducts
              .where((product) => 
                  product.category.toLowerCase() == currentState.selectedCategory.toLowerCase())
              .toList();
          print('SEARCH DEBUG: Initialized _categoryProducts locally (${_categoryProducts.length} products)');
        }
        baseProducts = _categoryProducts;
        print('SEARCH DEBUG: Using _categoryProducts as base (${baseProducts.length} products)');
      }
      
      // Apply search filter to base products
      final filteredProducts = event.query.isEmpty
          ? baseProducts
          : baseProducts
              .where((product) =>
                  product.title.toLowerCase().contains(event.query.toLowerCase()))
              .toList();
      
      print('SEARCH DEBUG: Final filtered products: ${filteredProducts.length}');
              
      emit(currentState.copyWith(
        filteredProducts: filteredProducts,
        searchQuery: event.query,
      ));
    }
  }

  Future<void> _onFilterByCategory(FilterByCategoryEvent event, Emitter<ProductState> emit) async {
    print('BLOC: Filtering by category: ${event.category}');
    
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;

      if (event.category == 'All') {
        print('BLOC: Showing all products (no API call)');
        _categoryProducts = _allProducts; // Store all products as base
        final filteredProducts = _filterAndSearchProducts(
          products: _allProducts,
          searchQuery: currentState.searchQuery,
          category: event.category,
        );
        emit(currentState.copyWith(
          filteredProducts: filteredProducts,
          selectedCategory: event.category,
        ));
      } else {
        print('BLOC: Calling API for category: ${event.category}');
        // Use the specific category use case
        final categoryResult = await getProductsByCategory(
          GetProductsByCategoryParams(category: event.category),
        );

        categoryResult.fold(
              (failure) {
            print('BLOC: API failed, using local fallback for: ${event.category}');
            // Fallback to local filtering - ensure we have products to filter
            if (_allProducts.isNotEmpty) {
              _categoryProducts = _allProducts
                  .where((product) => product.category.toLowerCase() == event.category.toLowerCase())
                  .toList();
              
              final filteredProducts = currentState.searchQuery.isEmpty
                  ? _categoryProducts
                  : _categoryProducts
                      .where((product) =>
                          product.title.toLowerCase().contains(currentState.searchQuery.toLowerCase()))
                      .toList();
              
              emit(currentState.copyWith(
                filteredProducts: filteredProducts,
                selectedCategory: event.category,
              ));
            } else {
              // No products available at all
              emit(currentState.copyWith(
                filteredProducts: [],
                selectedCategory: event.category,
              ));
            }
          },
              (categoryProducts) {
            print('BLOC: API success, got ${categoryProducts.length} products for: ${event.category}');
            _categoryProducts = categoryProducts; // Store category products as base
            final filteredProducts = currentState.searchQuery.isEmpty
                ? categoryProducts
                : categoryProducts
                    .where((product) =>
                        product.title.toLowerCase().contains(currentState.searchQuery.toLowerCase()))
                    .toList();

            emit(currentState.copyWith(
              filteredProducts: filteredProducts,
              selectedCategory: event.category,
            ));
          },
        );
      }
    }
  }

  void _onSortProducts(SortProductsEvent event, Emitter<ProductState> emit) {
    if (state is ProductLoaded) {
      final currentState = state as ProductLoaded;
      final sortedProducts = List<Product>.from(currentState.filteredProducts);

      switch (event.sortType) {
        case SortType.priceLowToHigh:
          sortedProducts.sort((a, b) => a.price.compareTo(b.price));
          break;
        case SortType.priceHighToLow:
          sortedProducts.sort((a, b) => b.price.compareTo(a.price));
          break;
        case SortType.rating:
          sortedProducts.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
          break;
        case SortType.alphabetical:
          sortedProducts.sort((a, b) => a.title.compareTo(b.title));
          break;
        case SortType.none:
        // Keep original order
          break;
      }

      emit(currentState.copyWith(filteredProducts: sortedProducts));
    }
  }

  Future<void> _onRefreshProducts(RefreshProductsEvent event, Emitter<ProductState> emit) async {
    add(const LoadProductsEvent());
  }

  List<Product> _filterAndSearchProducts({
    required List<Product> products,
    required String searchQuery,
    required String category,
  }) {
    var filtered = products;

    // Filter by category
    if (category != 'All') {
      filtered = filtered
          .where((product) => product.category.toLowerCase() == category.toLowerCase())
          .toList();
    }

    // Filter by search query
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where((product) =>
      product.title.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    return filtered;
  }
}