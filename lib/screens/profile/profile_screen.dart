import 'package:ecommerce_ui/models/ecommerce_user.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/order_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../models/ecommerce_order.dart';
import '../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final orderCtrl = Get.find<OrderController>();
  ProfileController controller = Get.find<ProfileController>();
  EcommerceUser ecommerceUser = Get.arguments as EcommerceUser;
  final _formKey = GlobalKey<FormState>();

  // EcommerceUser user = controller.user;
  List<EcommerceOrder> ordersList = [];
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? phone = pref.getString("phone");
    if (phone != null) {
      ordersList = await orderCtrl.getEcommerceOrders(userPhone: phone);
      setState(() {});
    }
  }

  _loadWithPhoneNumber(String phone) async {
    ordersList = await orderCtrl.getEcommerceOrders(userPhone: phone);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Track Orders')),
      body: ordersList.isEmpty
          ? _getPhoneNo()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    ordersList[0].userName ?? "---",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(ordersList[0].userEmail ?? "---"),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(ordersList[0].userAddress ?? "---"),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: ordersList.length,
                    itemBuilder: (context, index) {
                      final order = ordersList[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          title: Text(
                            "Order ID: ${order.orderId}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 6),

                              _buildInfoRow("Amount", "₹${order.totalAmount}"),
                              const SizedBox(height: 6),

                              _buildInfoRow(
                                "Delivery Status",
                                order.deliveryStatus ?? "Processing",
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                "Expected Delivery Date",
                                order.expectedDeliveryDate ?? "Update Soon",
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                "Courier Name",
                                order.courierName ?? "Update Soon",
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                "Tracking No",
                                order.trackingNo ?? "Update Soon",
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                "Date",
                                order.creation.substring(0, 10),
                              ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {
                            if (order.items.isNotEmpty) {
                              Get.toNamed(
                                AppRoutes.orderStatusItems,
                                arguments: {
                                  'user': ecommerceUser,
                                  'order': order,
                                },
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),

                // ...user.orders.map(
                //   (order) => Card(
                //     child: ListTile(
                //       title: const Text('Order • Mock ID'),
                //       subtitle: Text(
                //         'Items: ${order.items.length} • Total \$${order.total.toStringAsFixed(2)}',
                //       ),
                //       trailing: const Icon(Icons.chevron_right),
                //     ),
                //   ),
                // ),
              ],
            ),
    );
  }

  Widget _getPhoneNo() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          /// Phone Number Field
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                hintText: "Enter phone number",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Phone number is required";
                }
                if (value.length != 10) {
                  return "Enter valid 10-digit phone number";
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 20),

          /// Get Orders Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  await _loadWithPhoneNumber(phoneController.text);
                }
              },
              child: const Text("Get Orders", style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "$label:",
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
