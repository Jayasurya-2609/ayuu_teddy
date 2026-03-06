import 'dart:io';
import 'dart:typed_data';
import 'package:ecommerce_ui/controllers/order_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../constant.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/checkout_details_controller.dart';
import '../../models/cart_item.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';
import 'package:file_picker/file_picker.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "UPI";
  Uint8List? screenshotBytes; // Store screenshot
  final orderCtrl = Get.find<OrderController>();
  final checkOUtCtrl = Get.find<CheckoutDetailsController>();

  Future<void> pickScreenshot() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true, // IMPORTANT 🔥
      );

      if (result != null && result.files.isNotEmpty) {
        screenshotBytes = result.files.first.bytes;
        Get.snackbar(
          'Added',
          'Image Uploaded Success',
          snackPosition: SnackPosition.BOTTOM,
        );
        setState(() {});
      }
    } catch (e) {
      print("Screenshot Picker Error: $e");
    }
  }

  Future<void> _openWhatsAppWithImages(List<CartItem> items) async {
    try {
      // Collect only unique front and back images (one set only)
      // Even if there are multiple cart items with different sizes, design is same
      Uint8List? frontImage;
      Uint8List? backImage;

      // Get the first item's images (all items have same design, only size differs)
      for (var item in items) {
        if (frontImage == null && item.frontEditedImage != null) {
          frontImage = item.frontEditedImage;
        }
        if (backImage == null && item.backEditedImage != null) {
          backImage = item.backEditedImage;
        }
        // Once we have both, break
        if (frontImage != null && backImage != null) break;
      }

      // Format WhatsApp number
      final cleanNumber = whatsappNumber.replaceAll(RegExp(r'[\s+]'), '');

      if (Platform.isAndroid) {
        // For Android: Open WhatsApp directly with number and share images
        await _shareToWhatsAppAndroid(frontImage, backImage, cleanNumber);
      } else if (Platform.isIOS) {
        // For iOS: Open WhatsApp with number, then share images
        await _openWhatsAppChat();
        if (frontImage != null || backImage != null) {
          await Future.delayed(const Duration(milliseconds: 500));
          await _shareToWhatsAppIOS(frontImage, backImage);
        }
      } else {
        // For desktop/Web: Just open WhatsApp Web
        await _openWhatsAppChat();
      }
    } catch (e) {
      print("Error opening WhatsApp with images: $e");
      // Fallback: just open WhatsApp chat
      await _openWhatsAppChat();
    }
  }

  Future<void> _shareToWhatsAppAndroid(
    Uint8List? frontImage,
    Uint8List? backImage,
    String phoneNumber,
  ) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final List<String> imagePaths = [];

      // Save images temporarily
      if (frontImage != null) {
        final frontFile = File('${tempDir.path}/front_design.png');
        await frontFile.writeAsBytes(frontImage);
        imagePaths.add(frontFile.path);
      }
      if (backImage != null) {
        final backFile = File('${tempDir.path}/back_design.png');
        await backFile.writeAsBytes(backImage);
        imagePaths.add(backFile.path);
      }

      if (imagePaths.isEmpty) {
        await _openWhatsAppChat();
        return;
      }

      // Use method channel to share directly to WhatsApp
      const platform = MethodChannel('com.example.ecommerce_ui/whatsapp');
      try {
        // Share images directly to WhatsApp using Android Intent
        final result = await platform.invokeMethod('shareToWhatsApp', {
          'phoneNumber': phoneNumber,
          'imagePaths': imagePaths,
        });

        if (result == true) {
          print("Successfully shared to WhatsApp");
        } else {
          // Fallback: use share_plus to share images
          print("Method channel returned false, using share_plus fallback");
          final filesToShare = imagePaths.map((path) => XFile(path)).toList();
          await Share.shareXFiles(filesToShare, text: 'Custom design images');
        }
      } on PlatformException catch (e) {
        print("Platform error: ${e.message}");
        // Fallback: use share_plus to share images (will show share menu)
        await Future.delayed(const Duration(milliseconds: 300));
        final filesToShare = imagePaths.map((path) => XFile(path)).toList();
        await Share.shareXFiles(filesToShare, text: 'Custom design images');
      } catch (e) {
        print("Error in method channel: $e");
        // Final fallback: use share_plus
        final filesToShare = imagePaths.map((path) => XFile(path)).toList();
        await Share.shareXFiles(filesToShare, text: 'Custom design images');
      }

      // Clean up after delay
      Future.delayed(const Duration(seconds: 5), () async {
        for (var path in imagePaths) {
          try {
            if (await File(path).exists()) {
              await File(path).delete();
            }
          } catch (e) {
            print("Error deleting temp file: $e");
          }
        }
      });
    } catch (e) {
      print("Error sharing to WhatsApp Android: $e");
      // Final fallback: always try to share images using share_plus
      try {
        final tempDir = await getTemporaryDirectory();
        final List<String> imagePaths = [];
        if (frontImage != null) {
          final frontFile = File('${tempDir.path}/front_design.png');
          await frontFile.writeAsBytes(frontImage);
          imagePaths.add(frontFile.path);
        }
        if (backImage != null) {
          final backFile = File('${tempDir.path}/back_design.png');
          await backFile.writeAsBytes(backImage);
          imagePaths.add(backFile.path);
        }
        if (imagePaths.isNotEmpty) {
          final filesToShare = imagePaths.map((path) => XFile(path)).toList();
          await Share.shareXFiles(filesToShare, text: 'Custom design images');
        } else {
          await _openWhatsAppChat();
        }
      } catch (e2) {
        print("Final fallback failed: $e2");
        await _openWhatsAppChat();
      }
    }
  }

  Future<void> _shareToWhatsAppIOS(
    Uint8List? frontImage,
    Uint8List? backImage,
  ) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final List<XFile> filesToShare = [];

      if (frontImage != null) {
        final frontFile = File('${tempDir.path}/front_design.png');
        await frontFile.writeAsBytes(frontImage);
        filesToShare.add(XFile(frontFile.path));
      }
      if (backImage != null) {
        final backFile = File('${tempDir.path}/back_design.png');
        await backFile.writeAsBytes(backImage);
        filesToShare.add(XFile(backFile.path));
      }

      if (filesToShare.isNotEmpty) {
        await Share.shareXFiles(filesToShare, text: 'Custom design images');
      }

      // Clean up
      Future.delayed(const Duration(seconds: 5), () async {
        for (var file in filesToShare) {
          try {
            if (await File(file.path).exists()) {
              await File(file.path).delete();
            }
          } catch (e) {
            print("Error deleting temp file: $e");
          }
        }
      });
    } catch (e) {
      print("Error sharing to WhatsApp iOS: $e");
    }
  }

  Future<void> _openWhatsAppChat() async {
    try {
      // Format WhatsApp number (remove any + or spaces)
      final cleanNumber = whatsappNumber.replaceAll(RegExp(r'[\s+]'), '');

      // WhatsApp URL format - try direct launch without checking first
      final url = Platform.isAndroid || Platform.isIOS
          ? Uri.parse(
              'whatsapp://send?phone=$cleanNumber&text=Order%20placed%20successfully',
            )
          : Uri.parse(
              'https://wa.me/$cleanNumber?text=Order%20placed%20successfully',
            );

      // Try to l aunch directly without canLaunchUrl check (avoids platform channel error)
      try {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (e) {
        // If WhatsApp app fails, try web version
        print("Failed to launch WhatsApp app: $e");
        final webUrl = Uri.parse(
          'https://wa.me/$cleanNumber?text=Order%20placed%20successfully',
        );
        try {
          await launchUrl(webUrl, mode: LaunchMode.externalApplication);
        } catch (e2) {
          print("Failed to launch WhatsApp Web: $e2");
          Get.snackbar(
            'WhatsApp',
            'Please contact: $cleanNumber',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      print("Error opening WhatsApp: $e");
      Get.snackbar(
        'Error',
        'Unable to open WhatsApp. Please contact: ${whatsappNumber.replaceAll(RegExp(r'[\s+]'), '')}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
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

    return Scaffold(
      appBar: AppBar(title: const Text("Payment"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Choose Payment Method",
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // COD option
            _paymentOption(
              icon: Icons.money,
              title: "Cash on Delivery (COD)",
              subtitle: "Pay when the product arrives",
              isSelected: selectedMethod == "COD",
              onTap: () => setState(() {
                selectedMethod = "COD";
                screenshotBytes = null;
              }),
            ),

            const SizedBox(height: 16),

            // UPI option
            _paymentOption(
              icon: Icons.qr_code_scanner,
              title: "UPI Payment",
              subtitle: "Scan QR and upload screenshot",
              isSelected: selectedMethod == "UPI",
              onTap: () => setState(() {
                selectedMethod = "UPI";
              }),
            ),

            const SizedBox(height: 25),

            // If UPI selected → Show QR + screenshot upload
            if (selectedMethod == "UPI") ...[
              Center(
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        QrImageView(
                          data: upiPayload,
                          size: 220,
                          backgroundColor: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Text("Scan & Pay"),
                        Text(
                          "₹${total.toStringAsFixed(2)}",
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 20,
                    ),
                  ),
                  onPressed: pickScreenshot,
                  icon: const Icon(Icons.upload),
                  label: const Text("Upload Payment Screenshot"),
                ),
              ),
              const SizedBox(height: 16),
              if (screenshotBytes != null)
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      screenshotBytes!,
                      width: 180,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
            ],
            const Spacer(),
            PrimaryButton(
              label: selectedMethod == "COD"
                  ? "Place Order (COD)"
                  : "Submit Payment",

              onPressed: () async {
                if (selectedMethod == "UPI" && screenshotBytes == null) {
                  Fluttertoast.showToast(
                    msg: "Please upload payment screenshot.",
                    toastLength: Toast.LENGTH_LONG,
                    gravity: ToastGravity.BOTTOM,
                    backgroundColor: Colors.black87,
                    textColor: Colors.white,
                    fontSize: 14,
                  );

                  // Get.snackbar("Error", "Please upload payment screenshot.");
                  return;
                }

                // Save order to DB (without images)
                bool? value = await orderCtrl.placeOrder(
                  orderSummary: summary,
                  phone: checkOUtCtrl.phone,
                  paymentType: selectedMethod,
                  screenShoot:
                      screenshotBytes != null && selectedMethod == "UPI"
                      ? screenshotBytes
                      : null,
                );
                print(value);
                if (value ?? false) {
                  cart.clear();
                  Get.offAllNamed(AppRoutes.orderSuccess, arguments: user);
                } else {
                  Get.snackbar(
                    'Failed',
                    'Order Placed Failed for some issue',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
            ),
          ],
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: Colors.blue),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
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
