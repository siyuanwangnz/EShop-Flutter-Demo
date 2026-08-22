import 'package:eshop_flutter_demo/core/utils/formatters.dart';
import 'package:eshop_flutter_demo/core/widgets/async_views.dart';
import 'package:eshop_flutter_demo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/bloc/order_bloc.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/widgets/order_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({required this.orderId, super.key});
  final String orderId;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Order $orderId')),
    body: BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        if (state.status == OrderStatus.loading && state.order == null) {
          return const AppLoadingView();
        }
        if (state.status == OrderStatus.failure && state.order == null) {
          return AppErrorView(message: state.error!);
        }
        final order = state.order;
        if (order == null) return const SizedBox.shrink();
        final isAdmin = context.read<AuthBloc>().state.user?.isAdmin == true;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Shipping', style: Theme.of(context).textTheme.titleLarge),
            if (order.user != null)
              Text('${order.user!.name} • ${order.user!.email}'),
            Text(
              '${order.shippingAddress.address}, ${order.shippingAddress.city} ${order.shippingAddress.postalCode}, ${order.shippingAddress.country}',
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                order.isDelivered ? Icons.check_circle : Icons.pending_outlined,
              ),
              title: Text(
                order.isDelivered
                    ? 'Delivered ${formatDate(order.deliveredAt)}'
                    : 'Not delivered',
              ),
            ),
            const Divider(),
            Text('Payment', style: Theme.of(context).textTheme.titleLarge),
            Text(order.paymentMethod),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                order.isPaid ? Icons.check_circle : Icons.pending_outlined,
              ),
              title: Text(
                order.isPaid ? 'Paid ${formatDate(order.paidAt)}' : 'Not paid',
              ),
            ),
            const Divider(),
            Text('Items', style: Theme.of(context).textTheme.titleLarge),
            ...order.items.map(
              (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.name),
                trailing: Text('${item.quantity} × ${formatMoney(item.price)}'),
              ),
            ),
            OrderSummary(
              items: order.itemsPrice,
              shipping: order.shippingPrice,
              tax: order.taxPrice,
              total: order.totalPrice,
              action: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed:
                        order.isPaid || state.status == OrderStatus.loading
                        ? null
                        : () => context.read<OrderBloc>().add(
                            OrderPaid(order.id),
                          ),
                    child: const Text('Pay for order'),
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed:
                          order.isDelivered ||
                              state.status == OrderStatus.loading
                          ? null
                          : () => context.read<OrderBloc>().add(
                              OrderDelivered(order.id),
                            ),
                      child: const Text('Mark as delivered'),
                    ),
                  ],
                  if (state.error != null)
                    Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
