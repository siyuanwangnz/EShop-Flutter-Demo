import 'dart:async';

import 'package:eshop_flutter_demo/app/dependencies.dart';
import 'package:eshop_flutter_demo/app/router/navigation_shell.dart';
import 'package:eshop_flutter_demo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eshop_flutter_demo/features/auth/presentation/views/login_page.dart';
import 'package:eshop_flutter_demo/features/auth/presentation/views/register_page.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/views/cart_page.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/views/payment_page.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/views/place_order_page.dart';
import 'package:eshop_flutter_demo/features/checkout/presentation/views/shipping_page.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/bloc/order_bloc.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/views/order_details_page.dart';
import 'package:eshop_flutter_demo/features/products/presentation/bloc/products_bloc.dart';
import 'package:eshop_flutter_demo/features/products/presentation/views/home_page.dart';
import 'package:eshop_flutter_demo/features/products/presentation/views/product_details_page.dart';
import 'package:eshop_flutter_demo/features/profile/presentation/views/profile_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter(
  AppDependencies dependencies,
  AuthBloc authBloc,
) => GoRouter(
  initialLocation: '/home',
  refreshListenable: _BlocListenable(authBloc),
  redirect: (context, state) {
    final status = authBloc.state.status;
    final protected =
        state.matchedLocation.startsWith('/checkout') ||
        state.matchedLocation.startsWith('/orders');
    final authRoute =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    if (status == AuthStatus.checking) return null;
    if (protected && status == AuthStatus.unauthenticated) {
      return '/login?redirect=${Uri.encodeComponent(state.uri.toString())}';
    }
    if (authRoute && status == AuthStatus.authenticated) {
      return state.uri.queryParameters['redirect'] ?? '/home';
    }
    return null;
  },
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) =>
          NavigationShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    ProductsBloc(dependencies.productRepository)
                      ..add(const ProductsRequested()),
                child: const HomePage(),
              ),
              routes: [
                GoRoute(
                  path: 'products/:id',
                  builder: (_, state) => BlocProvider(
                    create: (_) =>
                        ProductDetailsBloc(dependencies.productRepository)..add(
                          ProductDetailsRequested(state.pathParameters['id']!),
                        ),
                    child: ProductDetailsPage(
                      productId: state.pathParameters['id']!,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/cart', builder: (_, _) => const CartPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, _) => BlocProvider(
                create: (_) => OrdersBloc(dependencies.orderRepository),
                child: const ProfilePage(),
              ),
              routes: [
                GoRoute(
                  path: '/orders/:id',
                  builder: (_, state) => BlocProvider(
                    create: (_) =>
                        OrderBloc(dependencies.orderRepository)
                          ..add(OrderRequested(state.pathParameters['id']!)),
                    child: OrderDetailsPage(
                      orderId: state.pathParameters['id']!,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/login',
      builder: (_, state) =>
          LoginPage(redirect: state.uri.queryParameters['redirect']),
    ),
    GoRoute(
      path: '/register',
      builder: (_, state) =>
          RegisterPage(redirect: state.uri.queryParameters['redirect']),
    ),
    GoRoute(
      path: '/checkout/shipping',
      builder: (_, _) => const ShippingPage(),
    ),
    GoRoute(
      path: '/checkout/payment',
      redirect: (context, state) =>
          context.read<CartBloc>().state.shippingAddress?.isComplete == true
          ? null
          : '/checkout/shipping',
      builder: (_, _) => const PaymentPage(),
    ),
    GoRoute(
      path: '/checkout/review',
      redirect: (context, state) {
        final cart = context.read<CartBloc>().state;
        if (cart.shippingAddress?.isComplete != true) {
          return '/checkout/shipping';
        }
        if (cart.paymentMethod == null) return '/checkout/payment';
        if (cart.items.isEmpty) return '/cart';
        return null;
      },
      builder: (_, _) => BlocProvider(
        create: (_) => OrderBloc(dependencies.orderRepository),
        child: const PlaceOrderPage(),
      ),
    ),
  ],
);

class _BlocListenable extends ChangeNotifier {
  _BlocListenable(AuthBloc bloc) {
    _subscription = bloc.stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<AuthState> _subscription;
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
