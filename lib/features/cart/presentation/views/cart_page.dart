import 'package:eshop_flutter_demo/core/utils/formatters.dart';
import 'package:eshop_flutter_demo/core/widgets/async_views.dart';
import 'package:eshop_flutter_demo/core/widgets/product_image.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Shopping cart')),
    body: BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (!state.isReady) return const AppLoadingView();
        if (state.items.isEmpty) {
          return const EmptyView(
            icon: Icons.shopping_cart_outlined,
            message: 'Your cart is empty',
          );
        }
        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: state.items.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: SizedBox.square(
                      dimension: 64,
                      child: ProductImage(source: item.image),
                    ),
                    title: Text(item.name),
                    subtitle: Text(formatMoney(item.price)),
                    onTap: () =>
                        context.push('/home/products/${item.productId}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButton<int>(
                          value: item.quantity,
                          items: [
                            for (
                              var value = 1;
                              value <= item.countInStock;
                              value++
                            )
                              DropdownMenuItem(
                                value: value,
                                child: Text('$value'),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              context.read<CartBloc>().add(
                                CartQuantityChanged(item.productId, value),
                              );
                            }
                          },
                        ),
                        IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => context.read<CartBloc>().add(
                            CartItemRemoved(item.productId),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Subtotal (${state.itemCount} items)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatMoney(state.itemsPrice),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.push('/checkout/shipping'),
                        child: const Text('Proceed to checkout'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
