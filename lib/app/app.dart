import 'package:eshop_flutter_demo/app/dependencies.dart';
import 'package:eshop_flutter_demo/app/router/app_router.dart';
import 'package:eshop_flutter_demo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class EShopApp extends StatefulWidget {
  const EShopApp({required this.dependencies, super.key});
  final AppDependencies dependencies;
  @override
  State<EShopApp> createState() => _EShopAppState();
}

class _EShopAppState extends State<EShopApp> {
  late final AuthBloc authBloc;
  late final CartBloc cartBloc;
  late final GoRouter router;
  @override
  void initState() {
    super.initState();
    authBloc = AuthBloc(widget.dependencies.authRepository)
      ..add(const AuthSessionRequested());
    cartBloc = CartBloc(widget.dependencies.cartRepository)
      ..add(const CartStarted());
    router = createRouter(widget.dependencies, authBloc);
  }

  @override
  void dispose() {
    router.dispose();
    authBloc.close();
    cartBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: authBloc),
      BlocProvider.value(value: cartBloc),
    ],
    child: MaterialApp.router(
      title: 'EShop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      routerConfig: router,
    ),
  );
}
