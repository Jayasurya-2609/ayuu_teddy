import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';

class OrderSummaryScreen extends StatelessWidget {
  const OrderSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();
    final cart = Get.find<CartController>();
    EcommerceUser ecommerceUser = Get.arguments as EcommerceUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Order summary')),
      body: GetX<CartController>(
        init: cart,
        builder: (_) {
          final summary = controller.summary;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: summary.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final item = summary.items[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        tileColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: item.product.mainImageBytes == null
                              ? Image.asset(
                                  'assets/images/paceholder.png',
                                  fit: BoxFit.cover,
                                  width: 56,
                                  height: 56,
                                )
                              : Image.memory(
                                  item.product.mainImageBytes!,
                                  fit: BoxFit.cover,
                                  width: 56,
                                  height: 56,
                                ),
                        ),
                        title: Text(item.product.name ?? "--"),
                        subtitle: Text(
                          'Qty ${item.quantity} • Size ${item.selectedSize}',
                        ),
                        trailing: Text('₹${item.total.toStringAsFixed(2)}'),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _SummaryLine(label: 'Subtotal', value: summary.subtotal),
                _SummaryLine(label: 'Taxes (5%)', value: summary.taxes),
                _SummaryLine(label: 'Shipping', value: summary.shipping),
                const Divider(height: 32),
                _SummaryLine(
                  label: 'Grand total',
                  value: summary.total,
                  isBold: true,
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Continue to payment',
                  onPressed: () => Get.toNamed(
                    AppRoutes.payment,
                    arguments: {"summary": summary, "user": ecommerceUser},
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final double value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
