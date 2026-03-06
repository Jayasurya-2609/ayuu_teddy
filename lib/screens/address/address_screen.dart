import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/address_controller.dart';
import '../../models/address.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddressController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery address'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: controller.addresses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (_, index) {
                  final address = controller.addresses[index];
                  return _AddressCard(
                    address: address,
                    onSelect: () => controller.setDefault(address),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  label: const Text('Add new address'),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Deliver to this address',
                  onPressed: () => Get.toNamed(AppRoutes.orderSummary),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onSelect,
  });

  final Address address;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final selectedColor =
        address.isDefault ? Theme.of(context).colorScheme.primary : Colors.grey.shade200;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: selectedColor),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: selectedColor,
              ),
              const SizedBox(width: 12),
              Text(
                address.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              Switch(
                value: address.isDefault,
                onChanged: (_) => onSelect(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(address.recipient, style: Theme.of(context).textTheme.titleMedium),
          Text(address.phone),
          const SizedBox(height: 8),
          Text('${address.line1}, ${address.line2}'),
          Text('${address.city}, ${address.state} ${address.zip}'),
        ],
      ),
    );
  }
}











