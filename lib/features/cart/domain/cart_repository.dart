import 'package:eshop_flutter_demo/features/cart/domain/cart.dart';

class CartSnapshot {
  const CartSnapshot({
    this.items = const [],
    this.shippingAddress,
    this.paymentMethod,
  });
  final List<CartItem> items;
  final ShippingAddress? shippingAddress;
  final String? paymentMethod;
}

abstract interface class CartRepository {
  Future<CartSnapshot> load();
  Future<void> save(CartSnapshot snapshot);
  Future<void> clear();
}
