import 'package:eshop_flutter_demo/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});
  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late String method;
  bool _isSaving = false;
  @override
  void initState() {
    super.initState();
    method = context.read<CartBloc>().state.paymentMethod ?? 'PayPal';
  }

  @override
  Widget build(BuildContext context) => BlocListener<CartBloc, CartState>(
    listenWhen: (previous, current) =>
        _isSaving && previous.paymentMethod != current.paymentMethod,
    listener: (context, state) {
      _isSaving = false;
      context.push('/checkout/review');
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Payment method')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final value in const ['PayPal', 'Debit Card', 'Credit Card'])
            ListTile(
              leading: Icon(
                method == value
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              title: Text(value),
              onTap: () => setState(() => method = value),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (context.read<CartBloc>().state.paymentMethod == method) {
                context.push('/checkout/review');
                return;
              }
              _isSaving = true;
              context.read<CartBloc>().add(CartPaymentSaved(method));
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
}
