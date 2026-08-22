import 'dart:convert';
import 'package:eshop_flutter_demo/core/storage/secure_storage_service.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._storage);
  final SecureStorageService _storage;

  @override
  Future<CartSnapshot> load() async {
    final value = await _storage.read(StorageKeys.cart);
    if (value == null) return const CartSnapshot();
    try {
      final json = jsonDecode(value) as Map<String, dynamic>;
      final shipping = json['shippingAddress'];
      return CartSnapshot(
        items: (json['items'] as List<dynamic>? ?? [])
            .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
            .toList(),
        shippingAddress: shipping is Map<String, dynamic>
            ? ShippingAddress.fromJson(shipping)
            : null,
        paymentMethod: json['paymentMethod'] as String?,
      );
    } on Object {
      await clear();
      return const CartSnapshot();
    }
  }

  @override
  Future<void> save(CartSnapshot snapshot) => _storage.write(
    StorageKeys.cart,
    jsonEncode({
      'items': snapshot.items.map((item) => item.toJson()).toList(),
      'shippingAddress': snapshot.shippingAddress?.toJson(),
      'paymentMethod': snapshot.paymentMethod,
    }),
  );

  @override
  Future<void> clear() => _storage.delete(StorageKeys.cart);
}
