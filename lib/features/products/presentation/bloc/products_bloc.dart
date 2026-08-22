import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/products/domain/product.dart';
import 'package:eshop_flutter_demo/features/products/domain/product_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum LoadStatus { initial, loading, success, failure }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = LoadStatus.initial,
    this.products = const [],
    this.error,
  });
  final LoadStatus status;
  final List<Product> products;
  final String? error;
  @override
  List<Object?> get props => [status, products, error];
}

class ProductsRequested extends Equatable {
  const ProductsRequested();
  @override
  List<Object?> get props => [];
}

class ProductsBloc extends Bloc<ProductsRequested, ProductsState> {
  ProductsBloc(this._repository) : super(const ProductsState()) {
    on<ProductsRequested>((event, emit) async {
      emit(const ProductsState(status: LoadStatus.loading));
      try {
        emit(
          ProductsState(
            status: LoadStatus.success,
            products: await _repository.getProducts(),
          ),
        );
      } catch (error) {
        emit(
          ProductsState(status: LoadStatus.failure, error: error.toString()),
        );
      }
    });
  }
  final ProductRepository _repository;
}

class ProductDetailsState extends Equatable {
  const ProductDetailsState({
    this.status = LoadStatus.initial,
    this.product,
    this.error,
  });
  final LoadStatus status;
  final Product? product;
  final String? error;
  @override
  List<Object?> get props => [status, product, error];
}

class ProductDetailsRequested extends Equatable {
  const ProductDetailsRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class ProductDetailsBloc
    extends Bloc<ProductDetailsRequested, ProductDetailsState> {
  ProductDetailsBloc(this._repository) : super(const ProductDetailsState()) {
    on<ProductDetailsRequested>((event, emit) async {
      emit(const ProductDetailsState(status: LoadStatus.loading));
      try {
        emit(
          ProductDetailsState(
            status: LoadStatus.success,
            product: await _repository.getProduct(event.id),
          ),
        );
      } catch (error) {
        emit(
          ProductDetailsState(
            status: LoadStatus.failure,
            error: error.toString(),
          ),
        );
      }
    });
  }
  final ProductRepository _repository;
}
