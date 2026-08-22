import 'package:eshop_flutter_demo/features/products/domain/product.dart';

abstract interface class ProductRepository {
  Future<List<Product>> getProducts();
  Future<Product> getProduct(String id);
}
