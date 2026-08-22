import 'package:eshop_flutter_demo/features/cart/domain/cart.dart';
import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ShippingPage extends StatefulWidget {
  const ShippingPage({super.key});
  @override
  State<ShippingPage> createState() => _ShippingPageState();
}

class _ShippingPageState extends State<ShippingPage> {
  final key = GlobalKey<FormState>();
  late final List<TextEditingController> controllers;
  ShippingAddress? _pendingAddress;
  @override
  void initState() {
    super.initState();
    final address = context.read<CartBloc>().state.shippingAddress;
    controllers = [
      address?.address,
      address?.city,
      address?.postalCode,
      address?.country,
    ].map((v) => TextEditingController(text: v)).toList();
  }

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<CartBloc, CartState>(
    listenWhen: (previous, current) =>
        _pendingAddress != null &&
        previous.shippingAddress != current.shippingAddress &&
        current.shippingAddress == _pendingAddress,
    listener: (context, state) {
      _pendingAddress = null;
      context.push('/checkout/payment');
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Shipping')),
      body: Form(
        key: key,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (var i = 0; i < controllers.length; i++) ...[
              TextFormField(
                controller: controllers[i],
                decoration: InputDecoration(
                  labelText: const [
                    'Address',
                    'City',
                    'Postal code',
                    'Country',
                  ][i],
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
            ],
            FilledButton(
              onPressed: () {
                if (!key.currentState!.validate()) return;
                _pendingAddress = ShippingAddress(
                  address: controllers[0].text.trim(),
                  city: controllers[1].text.trim(),
                  postalCode: controllers[2].text.trim(),
                  country: controllers[3].text.trim(),
                );
                context.read<CartBloc>().add(
                  CartShippingSaved(_pendingAddress!),
                );
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    ),
  );
}
