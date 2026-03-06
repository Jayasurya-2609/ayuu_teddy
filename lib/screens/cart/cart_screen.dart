import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../models/cart_item.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quantity_stepper.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CartController>();
    EcommerceUser? ecommerceUser = Get.arguments;

    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: Obx(() {
        if (controller.items.isEmpty) {
          return const Center(child: Text('Your cart is empty.'));
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: controller.items.length,
                itemBuilder: (_, index) {
                  final item = controller.items[index];
                  return _CartTile(
                    item: item,
                    onQuantityChanged: (value) =>
                        controller.updateQuantity(item, value),
                    onRemove: () => controller.removeItem(item),
                    // onEdit: item.isCustomized
                    //     ? () {
                    //         // Navigate to editor with existing images
                    //         Get.toNamed(
                    //           AppRoutes.editDress,
                    //           arguments: {
                    //             "product": item.product,
                    //             "user": ecommerceUser,
                    //             "front_image": item.frontEditedImage,
                    //             "back_image": item.backEditedImage,
                    //             "cart_item": item,
                    //           },
                    //         );
                    //       }
                    //     : null,
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 16),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _SummaryRow(label: 'Subtotal', value: controller.subtotal),
                  // _SummaryRow(label: 'Taxes (5%)', value: controller.taxes),
                  _SummaryRow(label: 'Shipping', value: controller.shipping),
                  const Divider(height: 32),
                  _SummaryRow(
                    label: 'Total',
                    value: controller.total,
                    isBold: true,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Proceed to checkout',
                    onPressed: () => Get.toNamed(
                      AppRoutes.checkoutDetails,
                      arguments: ecommerceUser,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
    this.onEdit,
  });

  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          // Show front/back preview for customized items, otherwise product image
          item.isCustomized &&
                  (item.frontEditedImage != null ||
                      item.backEditedImage != null)
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey.shade200,
                        child: item.frontEditedImage != null
                            ? Image.memory(
                                item.frontEditedImage!,
                                fit: BoxFit.cover,
                                width: 80,
                                height: 80,
                              )
                            : item.backEditedImage != null
                            ? Image.memory(
                                item.backEditedImage!,
                                fit: BoxFit.cover,
                                width: 80,
                                height: 80,
                              )
                            : const Icon(Icons.image),
                      ),
                    ),
                    if (item.frontEditedImage != null &&
                        item.backEditedImage != null)
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '2',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: item.product.mainImageBytes == null
                      ? Image.asset(
                          'assets/images/paceholder.png',
                          fit: BoxFit.cover,
                          width: 80,
                          height: 80,
                        )
                      : Image.memory(
                          item.product.mainImageBytes!,
                          fit: BoxFit.cover,
                          width: 80,
                          height: 80,
                        ),
                ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name ?? "--",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (item.isCustomized)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        if (item.frontEditedImage != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Front',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        if (item.frontEditedImage != null &&
                            item.backEditedImage != null)
                          const SizedBox(width: 4),
                        if (item.backEditedImage != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Back',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Text(
                  'Size: ${item.selectedSize}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                QuantityStepper(
                  value: item.quantity,
                  onChanged: onQuantityChanged,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEdit != null)
                    IconButton(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit),
                      tooltip: 'Edit Design',
                      color: Colors.blue,
                    ),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (item.isCustomized)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Customized',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Text(
                '₹${item.total.toStringAsFixed(2)}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final double value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text('₹${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
