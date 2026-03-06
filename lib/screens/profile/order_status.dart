import 'package:ecommerce_ui/models/ecommerce_order.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/product_controller.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';

class OrderStatusItems extends StatefulWidget {
  const OrderStatusItems({super.key});

  @override
  State<OrderStatusItems> createState() => _OrderStatusItemsState();
}

class _OrderStatusItemsState extends State<OrderStatusItems> {
  final Map<String, dynamic> args = Get.arguments as Map<String, dynamic>;
  EcommerceUser? ecommerceUser;
  EcommerceOrder? ecommerceOrder;

  @override
  void initState() {
    super.initState();
    ecommerceUser = args['user'] as EcommerceUser;
    ecommerceOrder = args['order'] as EcommerceOrder;

    _load();
  }

  _load() async {
    if (ecommerceOrder != null && ecommerceOrder!.items.isNotEmpty) {
      for (OrderItem orderItem in ecommerceOrder!.items) {
        if (orderItem.image != null && orderItem.image!.isNotEmpty) {
          final bytes = await ProductController().fetchImageWithToken(
            orderItem.image!,
          );
          orderItem.imageBytes = bytes;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // final controller = Get.find<OrderController>();
    // final cart = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Order summary')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: ecommerceOrder!.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final item = ecommerceOrder!.items[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: item.imageBytes == null
                          ? Image.asset(
                              'assets/images/paceholder.png',
                              fit: BoxFit.cover,
                              width: 56,
                              height: 56,
                            )
                          : Image.memory(
                              item.imageBytes!,
                              fit: BoxFit.cover,
                              width: 56,
                              height: 56,
                            ),
                    ),
                    title: Text(item.productId ?? "--"),
                    subtitle: Text('Qty ${item.quantity} • Size ${item.size}'),
                    trailing: Text('₹${item.totalAmount.toStringAsFixed(2)}'),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            _SummaryLine(
              label: 'Total Amount',
              value: ecommerceOrder!.totalAmount,
            ),
            // _SummaryLine(label: 'Shipping', value: summary.shipping),
            // _SummaryLine(label: 'Taxes', value: summary.taxes),
            // const Divider(height: 32),
            // _SummaryLine(
            //   label: 'Grand total',
            //   value: summary.total,
            //   isBold: true,
            // ),
          ],
        ),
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
