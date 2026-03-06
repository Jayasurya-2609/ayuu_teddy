import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/keychain_edit_controller.dart';
import '../../models/ecommerce_product.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import 'clips.dart';

class EditKeychainPage extends StatefulWidget {
  const EditKeychainPage({super.key});

  @override
  State<EditKeychainPage> createState() => _EditKeychainPageState();
}

class _EditKeychainPageState extends State<EditKeychainPage> {
  final GlobalKey previewKey = GlobalKey();

  final args = Get.arguments;

  EcommerceProduct? product;

  EcommerceUser? user;

  @override
  void initState() {
    super.initState();
    user = args["user"];
    product = args["product"];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<KeychainEditController>(
      init: KeychainEditController(),
      builder: (controller) {
        return Scaffold(
          bottomNavigationBar: SafeArea(
            bottom: true,
            child: ElevatedButton(
              onPressed: () async {
                product;
                Uint8List? image = await controller.exportKeychainBytes(
                  previewKey,
                );
                if (image != null) {
                  final cartController = Get.find<CartController>();
                  cartController.addToCart(
                    product!,
                    size: "1",
                    qty: 1,
                    frontEditedImage: image,
                  );
                  Get.toNamed(AppRoutes.cart, arguments: user);
                }
              },
              child: Text("Place Order"),
            ),
          ),
          appBar: AppBar(
            title: const Text("Customize Keychain"),
            centerTitle: true,
          ),
          body: Column(
            children: [
              /// 🔹 TOP LARGE PREVIEW AREA
              Expanded(
                flex: 7,
                child: Center(
                  child: GestureDetector(
                    onTap: controller.pickImage,
                    child: RepaintBoundary(
                      key: previewKey,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          /// KEYCHAIN BODY
                          ClipPath(
                            clipper: getClipper(controller.selectedShape),
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.8,
                              height: MediaQuery.of(context).size.width * 0.8,
                              color: Colors.white,
                              child: controller.selectedImage != null
                                  ? InteractiveViewer(
                                      transformationController:
                                          controller.transformController,
                                      minScale: 1,
                                      maxScale: 4,
                                      child: Image.memory(
                                        controller.selectedImage!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Center(
                                      child: Icon(
                                        Icons.add_photo_alternate,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    ),
                            ),
                          ),

                          /// KEYCHAIN HOLE
                          Positioned(
                            top: 10,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade400,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              /// 🔹 BOTTOM SHAPE SELECTOR (NO GAP ABOVE)
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Select Shape",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          shapeButton(
                            controller,
                            KeychainShape.square,
                            Icons.crop_square,
                          ),
                          shapeButton(
                            controller,
                            KeychainShape.circle,
                            Icons.circle,
                          ),
                          // shapeButton(
                          //   controller,
                          //   KeychainShape.hexagon,
                          //   Icons.hexagon,
                          // ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔘 SHAPE BUTTON
  Widget shapeButton(
    KeychainEditController controller,
    KeychainShape shape,
    IconData icon,
  ) {
    final isSelected = controller.selectedShape == shape;

    return GestureDetector(
      onTap: () => controller.changeShape(shape),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Icon(icon, color: isSelected ? Colors.white : Colors.black),
      ),
    );
  }
}
