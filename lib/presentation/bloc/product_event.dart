import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object> get props => [];
}

class LoadProductsEvent extends ProductEvent {
  const LoadProductsEvent();
}

class LoadCategoriesEvent extends ProductEvent {
  const LoadCategoriesEvent();
}

class SearchProductsEvent extends ProductEvent {
  final String query;

  const SearchProductsEvent(this.query);

  @override
  List<Object> get props => [query];
}

class FilterByCategoryEvent extends ProductEvent {
  final String category;

  const FilterByCategoryEvent(this.category);

  @override
  List<Object> get props => [category];
}

class SortProductsEvent extends ProductEvent {
  final SortType sortType;

  const SortProductsEvent(this.sortType);

  @override
  List<Object> get props => [sortType];
}

class RefreshProductsEvent extends ProductEvent {
  const RefreshProductsEvent();
}

enum SortType {
  none,
  priceLowToHigh,
  priceHighToLow,
  rating,
  alphabetical,
}