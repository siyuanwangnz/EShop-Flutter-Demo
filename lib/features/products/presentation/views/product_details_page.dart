import 'package:eshop_flutter_demo/core/utils/formatters.dart';
import 'package:eshop_flutter_demo/core/widgets/async_views.dart';
import 'package:eshop_flutter_demo/core/widgets/product_image.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:eshop_flutter_demo/features/products/presentation/bloc/products_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({required this.productId, super.key});
  final String productId;
  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Product details')),
    body: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        if (state.status == LoadStatus.loading ||
            state.status == LoadStatus.initial) {
          return const AppLoadingView();
        }
        if (state.status == LoadStatus.failure) {
          return AppErrorView(
            message: state.error ?? 'Unable to load product.',
          );
        }
        final product = state.product!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ProductImage(
                source: product.image,
                fit: BoxFit.contain,
                placeholderSize: 64,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star),
                const SizedBox(width: 4),
                Text('${product.rating} (${product.numReviews} reviews)'),
              ],
            ),
            const Divider(height: 32),
            Text(
              formatMoney(product.price),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(product.description),
            const SizedBox(height: 20),
            Text(product.countInStock > 0 ? 'In stock' : 'Out of stock'),
            if (product.countInStock > 0) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: quantity,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (var value = 1; value <= product.countInStock; value++)
                    DropdownMenuItem(value: value, child: Text('$value')),
                ],
                onChanged: (value) => setState(() => quantity = value ?? 1),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: product.countInStock == 0
                  ? null
                  : () {
                      context.read<CartBloc>().add(
                        CartProductAdded(product, quantity),
                      );
                      context.go('/cart');
                    },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
          ],
        );
      },
    ),
  );
}
