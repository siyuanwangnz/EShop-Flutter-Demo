import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/products/domain/product.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.price,
    required this.countInStock,
    required this.quantity,
  });
  final String productId;
  final String name;
  final String image;
  final double price;
  final int countInStock;
  final int quantity;

  factory CartItem.fromProduct(Product product, int quantity) => CartItem(
    productId: product.id,
    name: product.name,
    image: product.image,
    price: product.price,
    countInStock: product.countInStock,
    quantity: quantity,
  );
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: (json['product'] ?? '').toString(),
    name: (json['name'] ?? '').toString(),
    image: (json['image'] ?? '').toString(),
    price: (json['price'] as num?)?.toDouble() ?? 0,
    countInStock: (json['countInStock'] as num?)?.toInt() ?? 0,
    quantity: (json['qty'] as num?)?.toInt() ?? 1,
  );
  Map<String, dynamic> toJson() => {
    'product': productId,
    'name': name,
    'image': image,
    'price': price,
    'countInStock': countInStock,
    'qty': quantity,
  };
  CartItem copyWith({int? quantity}) => CartItem(
    productId: productId,
    name: name,
    image: image,
    price: price,
    countInStock: countInStock,
    quantity: quantity ?? this.quantity,
  );
  @override
  List<Object?> get props => [
    productId,
    name,
    image,
    price,
    countInStock,
    quantity,
  ];
}

class ShippingAddress extends Equatable {
  const ShippingAddress({
    required this.address,
    required this.city,
    required this.postalCode,
    required this.country,
  });
  final String address;
  final String city;
  final String postalCode;
  final String country;
  bool get isComplete =>
      [address, city, postalCode, country].every((value) => value.isNotEmpty);
  factory ShippingAddress.fromJson(Map<String, dynamic> json) =>
      ShippingAddress(
        address: (json['address'] ?? '').toString(),
        city: (json['city'] ?? '').toString(),
        postalCode: (json['postalCode'] ?? '').toString(),
        country: (json['country'] ?? '').toString(),
      );
  Map<String, dynamic> toJson() => {
    'address': address,
    'city': city,
    'postalCode': postalCode,
    'country': country,
  };
  @override
  List<Object?> get props => [address, city, postalCode, country];
}
