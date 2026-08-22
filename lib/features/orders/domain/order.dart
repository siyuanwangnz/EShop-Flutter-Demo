import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/auth/domain/user.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart.dart';

class Order extends Equatable {
  const Order({
    required this.id,
    required this.items,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.itemsPrice,
    required this.shippingPrice,
    required this.taxPrice,
    required this.totalPrice,
    required this.isPaid,
    required this.isDelivered,
    this.user,
    this.createdAt,
    this.paidAt,
    this.deliveredAt,
  });
  final String id;
  final List<CartItem> items;
  final ShippingAddress shippingAddress;
  final String paymentMethod;
  final double itemsPrice, shippingPrice, taxPrice, totalPrice;
  final bool isPaid, isDelivered;
  final User? user;
  final DateTime? createdAt, paidAt, deliveredAt;

  factory Order.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return Order(
      id: (json['_id'] ?? '').toString(),
      items: (json['orderItems'] as List<dynamic>? ?? [])
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      shippingAddress: ShippingAddress.fromJson(
        json['shippingAddress'] as Map<String, dynamic>? ?? const {},
      ),
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      itemsPrice: (json['itemsPrice'] as num?)?.toDouble() ?? 0,
      shippingPrice: (json['shippingPrice'] as num?)?.toDouble() ?? 0,
      taxPrice: (json['taxPrice'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      isPaid: json['isPaid'] == true,
      isDelivered: json['isDelivered'] == true,
      user: userJson is Map<String, dynamic>
          ? User(
              id: (userJson['_id'] ?? '').toString(),
              name: (userJson['name'] ?? '').toString(),
              email: (userJson['email'] ?? '').toString(),
              isAdmin: userJson['isAdmin'] == true,
            )
          : null,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      paidAt: DateTime.tryParse((json['paidAt'] ?? '').toString()),
      deliveredAt: DateTime.tryParse((json['deliveredAt'] ?? '').toString()),
    );
  }
  @override
  List<Object?> get props => [
    id,
    items,
    shippingAddress,
    paymentMethod,
    itemsPrice,
    shippingPrice,
    taxPrice,
    totalPrice,
    isPaid,
    isDelivered,
    user,
    createdAt,
    paidAt,
    deliveredAt,
  ];
}
