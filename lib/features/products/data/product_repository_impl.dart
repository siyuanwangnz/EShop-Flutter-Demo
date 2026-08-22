import 'package:dio/dio.dart';
import 'package:eshop_flutter_demo/core/error/app_exception.dart';
import 'package:eshop_flutter_demo/features/products/domain/product.dart';
import 'package:eshop_flutter_demo/features/products/domain/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<Product>> getProducts() async {
    try {
      final response = await _dio.get<List<dynamic>>('/api/products');
      return response.data!
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on DioException catch (error) {
      throw AppException.fromDio(error);
    }
  }

  @override
  Future<Product> getProduct(String id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/products/$id',
      );
      return Product.fromJson(response.data!);
    } on DioException catch (error) {
      throw AppException.fromDio(error);
    }
  }
}
