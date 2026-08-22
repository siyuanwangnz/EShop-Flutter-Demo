import 'package:equatable/equatable.dart';
import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';
import 'package:eshop_flutter_demo/features/orders/domain/order.dart';
import 'package:eshop_flutter_demo/features/orders/domain/order_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum OrderStatus { initial, loading, success, failure }

class OrderState extends Equatable {
  const OrderState({this.status = OrderStatus.initial, this.order, this.error});
  final OrderStatus status;
  final Order? order;
  final String? error;
  @override
  List<Object?> get props => [status, order, error];
}

sealed class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}

class OrderRequested extends OrderEvent {
  const OrderRequested(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class OrderPlaced extends OrderEvent {
  const OrderPlaced(this.cart);
  final CartSnapshot cart;
  @override
  List<Object?> get props => [cart];
}

class OrderPaid extends OrderEvent {
  const OrderPaid(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class OrderDelivered extends OrderEvent {
  const OrderDelivered(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc(this._repository) : super(const OrderState()) {
    on<OrderRequested>(
      (event, emit) => _run(emit, () => _repository.getOrder(event.id)),
    );
    on<OrderPlaced>(
      (event, emit) => _run(emit, () => _repository.createOrder(event.cart)),
    );
    on<OrderPaid>(
      (event, emit) => _run(emit, () => _repository.payOrder(event.id)),
    );
    on<OrderDelivered>(
      (event, emit) => _run(emit, () => _repository.deliverOrder(event.id)),
    );
  }
  final OrderRepository _repository;
  Future<void> _run(
    Emitter<OrderState> emit,
    Future<Order> Function() action,
  ) async {
    emit(OrderState(status: OrderStatus.loading, order: state.order));
    try {
      emit(OrderState(status: OrderStatus.success, order: await action()));
    } catch (error) {
      emit(
        OrderState(
          status: OrderStatus.failure,
          order: state.order,
          error: error.toString(),
        ),
      );
    }
  }
}

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrderStatus.initial,
    this.orders = const [],
    this.error,
  });
  final OrderStatus status;
  final List<Order> orders;
  final String? error;
  @override
  List<Object?> get props => [status, orders, error];
}

class OrdersRequested extends Equatable {
  const OrdersRequested();
  @override
  List<Object?> get props => [];
}

class OrdersBloc extends Bloc<OrdersRequested, OrdersState> {
  OrdersBloc(this._repository) : super(const OrdersState()) {
    on<OrdersRequested>((event, emit) async {
      emit(const OrdersState(status: OrderStatus.loading));
      try {
        emit(
          OrdersState(
            status: OrderStatus.success,
            orders: await _repository.getMyOrders(),
          ),
        );
      } catch (error) {
        emit(OrdersState(status: OrderStatus.failure, error: error.toString()));
      }
    });
  }
  final OrderRepository _repository;
}
