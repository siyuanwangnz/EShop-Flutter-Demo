import 'package:eshop_flutter_demo/features/cart/domain/cart_repository.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/bloc/order_bloc.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/widgets/order_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PlaceOrderPage extends StatelessWidget {
  const PlaceOrderPage({super.key});
  @override
  Widget build(BuildContext context) => BlocListener<OrderBloc, OrderState>(
    listenWhen: (a, b) =>
        a.status != OrderStatus.success && b.status == OrderStatus.success,
    listener: (context, state) {
      context.read<CartBloc>().add(const CartCleared());
      context.go('/profile/orders/${state.order!.id}');
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Review order')),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, cart) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Shipping', style: Theme.of(context).textTheme.titleLarge),
            Text(
              '${cart.shippingAddress?.address}, ${cart.shippingAddress?.city} ${cart.shippingAddress?.postalCode}, ${cart.shippingAddress?.country}',
            ),
            const Divider(height: 32),
            Text('Payment', style: Theme.of(context).textTheme.titleLarge),
            Text(cart.paymentMethod ?? ''),
            const Divider(height: 32),
            Text('Order items', style: Theme.of(context).textTheme.titleLarge),
            ...cart.items.map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.name),
                trailing: Text(
                  '${item.quantity} × \$${item.price.toStringAsFixed(2)}',
                ),
              ),
            ),
            BlocBuilder<OrderBloc, OrderState>(
              builder: (context, state) => OrderSummary(
                items: cart.itemsPrice,
                shipping: cart.shippingPrice,
                tax: cart.taxPrice,
                total: cart.totalPrice,
                action: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.error != null)
                      Text(
                        state.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      onPressed:
                          state.status == OrderStatus.loading ||
                              cart.items.isEmpty
                          ? null
                          : () => context.read<OrderBloc>().add(
                              OrderPlaced(
                                CartSnapshot(
                                  items: cart.items,
                                  shippingAddress: cart.shippingAddress,
                                  paymentMethod: cart.paymentMethod,
                                ),
                              ),
                            ),
                      child: const Text('Place order'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
