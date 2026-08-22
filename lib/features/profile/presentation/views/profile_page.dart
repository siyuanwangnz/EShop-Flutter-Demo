import 'package:eshop_flutter_demo/core/utils/formatters.dart';
import 'package:eshop_flutter_demo/core/widgets/async_views.dart';
import 'package:eshop_flutter_demo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eshop_flutter_demo/features/orders/presentation/bloc/order_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return switch (state.status) {
          AuthStatus.checking => const Scaffold(body: AppLoadingView()),
          AuthStatus.unauthenticated => const _SignedOutProfileView(),
          AuthStatus.authenticated => const _AuthenticatedProfilePage(),
        };
      },
    );
  }
}

class _SignedOutProfileView extends StatelessWidget {
  const _SignedOutProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_circle_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                'Sign in to view your profile and orders',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.push('/login?redirect=/profile'),
                icon: const Icon(Icons.login),
                label: const Text('Sign in'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.push('/register?redirect=/profile'),
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthenticatedProfilePage extends StatefulWidget {
  const _AuthenticatedProfilePage();

  @override
  State<_AuthenticatedProfilePage> createState() =>
      _AuthenticatedProfilePageState();
}

class _AuthenticatedProfilePageState extends State<_AuthenticatedProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user!;
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    context.read<OrdersBloc>().add(const OrdersRequested());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'User profile',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          _buildProfileForm(),
          const Divider(height: 40),
          Text('My orders', style: Theme.of(context).textTheme.headlineSmall),
          _buildOrders(),
        ],
      ),
    );
  }

  Widget _buildProfileForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Enter your name' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value == null || !value.contains('@')
                ? 'Enter a valid email'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'New password (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmationController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm password',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value != _passwordController.text
                ? 'Passwords do not match'
                : null,
          ),
          const SizedBox(height: 12),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) => Column(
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
                  onPressed: state.isSubmitting ? null : _updateProfile,
                  child: const Text('Update profile'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrders() {
    return BlocBuilder<OrdersBloc, OrdersState>(
      builder: (context, state) {
        if (state.status == OrderStatus.loading ||
            state.status == OrderStatus.initial) {
          return const SizedBox(height: 160, child: AppLoadingView());
        }
        if (state.status == OrderStatus.failure) {
          return AppErrorView(
            message: state.error ?? 'Unable to load orders.',
            onRetry: () =>
                context.read<OrdersBloc>().add(const OrdersRequested()),
          );
        }
        if (state.orders.isEmpty) {
          return const SizedBox(
            height: 160,
            child: EmptyView(
              icon: Icons.receipt_long_outlined,
              message: 'No orders yet',
            ),
          );
        }
        return Column(
          children: state.orders
              .map(
                (order) => Card(
                  child: ListTile(
                    title: Text('Order ${order.id}'),
                    subtitle: Text(
                      '${formatDate(order.createdAt)}  •  '
                      '${formatMoney(order.totalPrice)}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/profile/orders/${order.id}'),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  void _updateProfile() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      AuthProfileUpdateRequested(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text.isEmpty ? null : _passwordController.text,
      ),
    );
  }
}
