import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:fake_store/core/error/failures.dart';
import 'package:fake_store/domain/entities/product.dart';
import 'package:fake_store/domain/repositories/product_repository.dart';
import 'usecase.dart';

class SearchProducts implements UseCase<List<Product>, SearchProductsParams> {
  final ProductRepository repository;

  SearchProducts(this.repository);

  @override
  Future<Either<Failure, List<Product>>> call(SearchProductsParams params) async {
    return await repository.searchProducts(params.query);
  }
}

class SearchProductsParams extends Equatable {
  final String query;

  const SearchProductsParams({required this.query});

  @override
  List<Object> get props => [query];
}