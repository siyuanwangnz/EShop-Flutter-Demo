import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';
import 'package:eshop_flutter_demo/features/orders/domain/order.dart';

abstract interface class OrderRepository {
  Future<Order> createOrder(CartSnapshot cart);
  Future<Order> getOrder(String id);
  Future<List<Order>> getMyOrders();
  Future<Order> payOrder(String id);
  Future<Order> deliverOrder(String id);
}
