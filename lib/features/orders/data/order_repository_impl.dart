import 'package:dio/dio.dart';
import 'package:eshop_flutter_demo/core/error/app_exception.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';
import 'package:eshop_flutter_demo/features/orders/domain/order.dart';
import 'package:eshop_flutter_demo/features/orders/domain/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._dio);
  final Dio _dio;
  @override
  Future<Order> createOrder(CartSnapshot cart) async {
    final itemsPrice = cart.items.fold<double>(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );
    final shippingPrice = itemsPrice > 100 ? 0.0 : 100.0;
    final taxPrice = itemsPrice * 0.15;
    return _request(
      () => _dio.post<Map<String, dynamic>>(
        '/api/orders',
        data: {
          'orderItems': cart.items.map((item) => item.toJson()).toList(),
          'shippingAddress': cart.shippingAddress!.toJson(),
          'paymentMethod': cart.paymentMethod,
          'itemsPrice': itemsPrice.toStringAsFixed(2),
          'shippingPrice': shippingPrice.toStringAsFixed(2),
          'taxPrice': taxPrice.toStringAsFixed(2),
          'totalPrice': (itemsPrice + shippingPrice + taxPrice).toStringAsFixed(
            2,
          ),
        },
      ),
    );
  }

  @override
  Future<Order> getOrder(String id) =>
      _request(() => _dio.get<Map<String, dynamic>>('/api/orders/$id'));
  @override
  Future<List<Order>> getMyOrders() async {
    try {
      final response = await _dio.get<List<dynamic>>('/api/orders/myorders');
      return response.data!
          .map((json) => Order.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw AppException.fromDio(error);
    }
  }

  @override
  Future<Order> payOrder(String id) => _request(
    () => _dio.put<Map<String, dynamic>>(
      '/api/orders/$id/pay',
      data: {'isPaid': true},
    ),
  );
  @override
  Future<Order> deliverOrder(String id) => _request(
    () => _dio.put<Map<String, dynamic>>(
      '/api/orders/$id/deliver',
      data: {'isDelivered': true},
    ),
  );
  Future<Order> _request(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      return Order.fromJson((await request()).data!);
    } on DioException catch (error) {
      throw AppException.fromDio(error);
    }
  }
}
