import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';
import 'package:eshop_flutter_demo/features/products/domain/product.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.shippingAddress,
    this.paymentMethod,
    this.isReady = false,
  });
  final List<CartItem> items;
  final ShippingAddress? shippingAddress;
  final String? paymentMethod;
  final bool isReady;
  int get itemCount => items.fold(0, (total, item) => total + item.quantity);
  double get itemsPrice =>
      items.fold(0, (total, item) => total + item.price * item.quantity);
  double get shippingPrice => itemsPrice > 100 ? 0 : 100;
  double get taxPrice => itemsPrice * 0.15;
  double get totalPrice => itemsPrice + shippingPrice + taxPrice;
  @override
  List<Object?> get props => [items, shippingAddress, paymentMethod, isReady];
}

sealed class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartStarted extends CartEvent {
  const CartStarted();
}

class CartProductAdded extends CartEvent {
  const CartProductAdded(this.product, this.quantity);
  final Product product;
  final int quantity;
  @override
  List<Object?> get props => [product, quantity];
}

class CartQuantityChanged extends CartEvent {
  const CartQuantityChanged(this.productId, this.quantity);
  final String productId;
  final int quantity;
  @override
  List<Object?> get props => [productId, quantity];
}

class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productId);
  final String productId;
  @override
  List<Object?> get props => [productId];
}

class CartShippingSaved extends CartEvent {
  const CartShippingSaved(this.address);
  final ShippingAddress address;
  @override
  List<Object?> get props => [address];
}

class CartPaymentSaved extends CartEvent {
  const CartPaymentSaved(this.method);
  final String method;
  @override
  List<Object?> get props => [method];
}

class CartCleared extends CartEvent {
  const CartCleared();
}

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repository) : super(const CartState()) {
    on<CartStarted>(_start);
    on<CartProductAdded>(_add);
    on<CartQuantityChanged>(_changeQuantity);
    on<CartItemRemoved>(_remove);
    on<CartShippingSaved>(_saveShipping);
    on<CartPaymentSaved>(_savePayment);
    on<CartCleared>(_clear);
  }
  final CartRepository _repository;

  Future<void> _start(CartStarted event, Emitter<CartState> emit) async {
    final snapshot = await _repository.load();
    emit(
      CartState(
        items: snapshot.items,
        shippingAddress: snapshot.shippingAddress,
        paymentMethod: snapshot.paymentMethod,
        isReady: true,
      ),
    );
  }

  Future<void> _add(CartProductAdded event, Emitter<CartState> emit) async {
    final item = CartItem.fromProduct(event.product, event.quantity);
    final items = [...state.items];
    final index = items.indexWhere(
      (value) => value.productId == item.productId,
    );
    index < 0 ? items.add(item) : items[index] = item;
    await _emitAndSave(emit, items: items);
  }

  Future<void> _changeQuantity(
    CartQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    final items = state.items
        .map(
          (item) => item.productId == event.productId
              ? item.copyWith(quantity: event.quantity)
              : item,
        )
        .toList();
    await _emitAndSave(emit, items: items);
  }

  Future<void> _remove(CartItemRemoved event, Emitter<CartState> emit) async =>
      _emitAndSave(
        emit,
        items: state.items
            .where((item) => item.productId != event.productId)
            .toList(),
      );
  Future<void> _saveShipping(
    CartShippingSaved event,
    Emitter<CartState> emit,
  ) async => _emitAndSave(emit, shippingAddress: event.address);
  Future<void> _savePayment(
    CartPaymentSaved event,
    Emitter<CartState> emit,
  ) async => _emitAndSave(emit, paymentMethod: event.method);
  Future<void> _clear(CartCleared event, Emitter<CartState> emit) async {
    await _repository.clear();
    emit(const CartState(isReady: true));
  }

  Future<void> _emitAndSave(
    Emitter<CartState> emit, {
    List<CartItem>? items,
    ShippingAddress? shippingAddress,
    String? paymentMethod,
  }) async {
    final next = CartState(
      items: items ?? state.items,
      shippingAddress: shippingAddress ?? state.shippingAddress,
      paymentMethod: paymentMethod ?? state.paymentMethod,
      isReady: true,
    );
    await _repository.save(
      CartSnapshot(
        items: next.items,
        shippingAddress: next.shippingAddress,
        paymentMethod: next.paymentMethod,
      ),
    );
    emit(next);
  }
}
