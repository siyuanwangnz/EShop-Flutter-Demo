import 'package:eshop_flutter_demo/core/network/api_client.dart';
import 'package:eshop_flutter_demo/core/storage/secure_storage_service.dart';
import 'package:eshop_flutter_demo/features/auth/data/auth_repository_impl.dart';
import 'package:eshop_flutter_demo/features/auth/domain/auth_repository.dart';
import 'package:eshop_flutter_demo/features/cart/data/cart_repository_impl.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';
import 'package:eshop_flutter_demo/features/orders/data/order_repository_impl.dart';
import 'package:eshop_flutter_demo/features/orders/domain/order_repository.dart';
import 'package:eshop_flutter_demo/features/products/data/product_repository_impl.dart';
import 'package:eshop_flutter_demo/features/products/domain/product_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.productRepository,
    required this.cartRepository,
    required this.orderRepository,
  });
  final AuthRepository authRepository;
  final ProductRepository productRepository;
  final CartRepository cartRepository;
  final OrderRepository orderRepository;

  static Future<AppDependencies> create() async {
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    final storage = FlutterSecureStorageService(secureStorage);
    final dio = ApiClient(storage).dio;
    return AppDependencies(
      authRepository: AuthRepositoryImpl(dio, storage),
      productRepository: ProductRepositoryImpl(dio),
      cartRepository: CartRepositoryImpl(storage),
      orderRepository: OrderRepositoryImpl(dio),
    );
  }
}
