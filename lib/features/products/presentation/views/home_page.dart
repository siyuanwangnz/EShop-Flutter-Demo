import 'package:eshop_flutter_demo/core/widgets/async_views.dart';
import 'package:eshop_flutter_demo/features/products/presentation/bloc/products_bloc.dart';
import 'package:eshop_flutter_demo/features/products/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Products')),
    body: BlocBuilder<ProductsBloc, ProductsState>(
      builder: (context, state) => switch (state.status) {
        LoadStatus.initial || LoadStatus.loading => const AppLoadingView(),
        LoadStatus.failure => AppErrorView(
          message: state.error ?? 'Unable to load products.',
          onRetry: () =>
              context.read<ProductsBloc>().add(const ProductsRequested()),
        ),
        LoadStatus.success => RefreshIndicator(
          onRefresh: () async {
            context.read<ProductsBloc>().add(const ProductsRequested());
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 600
                  ? 3
                  : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  childAspectRatio: .62,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ProductCard(
                    product: product,
                    onTap: () => context.push('/home/products/${product.id}'),
                  );
                },
              );
            },
          ),
        ),
      },
    ),
  );
}
