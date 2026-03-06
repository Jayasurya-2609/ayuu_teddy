import 'dart:io';
import 'dart:typed_data';
import 'package:ecommerce_ui/controllers/order_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../constant.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/checkout_details_controller.dart';
import '../../models/cart_item.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "UPI";
  Uint8List? screenshotBytes;

  final orderCtrl = Get.find<OrderController>();
  final checkoutCtrl = Get.find<CheckoutDetailsController>();

  Future<void> pickScreenshot() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.isNotEmpty) {
      screenshotBytes = result.files.first.bytes;
      setState(() {});
      Get.snackbar(
        "Success",
        "Screenshot uploaded",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final args = Get.arguments;

    final summary = args["summary"];
    final user = args["user"];
    final total = cart.total;

    final upiPayload =
        'upi://pay?pa=mock@upi&pn=ShopSphere&am=${total.toStringAsFixed(2)}';

    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700;

    return Scaffold(
      appBar: AppBar(title: const Text("Payment"), centerTitle: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Choose Payment Method",
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),

                    // _paymentOption(
                    //   icon: Icons.money,
                    //   title: "Cash on Delivery",
                    //   subtitle: "Pay when product arrives",
                    //   isSelected: selectedMethod == "COD",
                    //   onTap: () {
                    //     setState(() {
                    //       selectedMethod = "COD";
                    //       screenshotBytes = null;
                    //     });
                    //   },
                    // ),
                    //
                    // const SizedBox(height: 12),
                    _paymentOption(
                      icon: Icons.qr_code,
                      title: "UPI Payment",
                      subtitle: "Scan QR & upload screenshot",
                      isSelected: selectedMethod == "UPI",
                      onTap: () {
                        setState(() {
                          selectedMethod = "UPI";
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    if (selectedMethod == "UPI") ...[
                      Center(
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                QrImageView(
                                  data: upiPayload,
                                  size: isSmallScreen ? 160 : 220,
                                  backgroundColor: Colors.white,
                                ),
                                const SizedBox(height: 12),
                                Text("Scan & Pay"),
                                Text(
                                  "₹${total.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Center(
                        child: ElevatedButton.icon(
                          onPressed: pickScreenshot,
                          icon: const Icon(Icons.upload),
                          label: const Text("Upload Screenshot"),
                        ),
                      ),

                      if (screenshotBytes != null) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              screenshotBytes!,
                              width: isSmallScreen ? 120 : 180,
                              height: isSmallScreen ? 120 : 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: 30),

                    PrimaryButton(
                      label: selectedMethod == "COD"
                          ? "Place Order (COD)"
                          : "Submit Payment",
                      onPressed: () async {
                        if (selectedMethod == "UPI" &&
                            screenshotBytes == null) {
                          Fluttertoast.showToast(
                            msg: "Please upload payment screenshot",
                            gravity: ToastGravity.BOTTOM,
                          );
                          return;
                        }

                        final success = await orderCtrl.placeOrder(
                          orderSummary: summary,
                          phone: checkoutCtrl.phone,
                          paymentType: selectedMethod,
                          screenShoot: screenshotBytes,
                        );

                        if (success ?? false) {
                          cart.clear();
                          Get.offAllNamed(
                            AppRoutes.orderSuccess,
                            arguments: user,
                          );
                        } else {
                          Get.snackbar(
                            "Failed",
                            "Order placement failed",
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _paymentOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? Colors.blue.withOpacity(0.08) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.blue),
          ],
        ),
      ),
    );
  }
}
