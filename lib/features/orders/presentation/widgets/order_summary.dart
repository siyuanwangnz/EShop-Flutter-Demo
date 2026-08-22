import 'package:eshop_flutter_demo/core/utils/formatters.dart';
import 'package:flutter/material.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary({
    required this.items,
    required this.shipping,
    required this.tax,
    required this.total,
    this.action,
    super.key,
  });
  final double items, shipping, tax, total;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order summary', style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          _row('Items', items),
          _row('Shipping', shipping),
          _row('Tax', tax),
          const Divider(),
          _row('Total', total, bold: true),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
  Widget _row(String label, double value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          formatMoney(value),
          style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null,
        ),
      ],
    ),
  );
}
