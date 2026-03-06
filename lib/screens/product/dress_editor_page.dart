import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:ecommerce_ui/screens/cart/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import '../../controllers/dress_edit_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../models/cart_item.dart';
import '../../models/ecommerce_product.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/size_quantity_dialog.dart';
import '../../utils/whatsapp_helper.dart';

class TShirtDesignerPage extends StatefulWidget {
  const TShirtDesignerPage({super.key});

  @override
  State<TShirtDesignerPage> createState() => _TShirtDesignerPageState();
}

class _TShirtDesignerPageState extends State<TShirtDesignerPage> {
  final TShirtController tShirtController = Get.put(TShirtController());
  final args = Get.arguments;
  final GlobalKey previewKey = GlobalKey();

  EcommerceProduct? product;
  EcommerceUser? user;
  CartItem? cartItem; // For editing existing cart items

  @override
  void initState() {
    super.initState();
    user = args["user"];
    product = args["product"];
    cartItem = args["cart_item"]; // May be null for new items

    // If editing from cart with both images, load existing front image
    // User can edit either side, but we start on front
    if (cartItem != null && cartItem!.frontEditedImage != null) {
      tShirtController.savedFrontImage = cartItem!.frontEditedImage;
      // If back also exists, we can start on front to allow editing either side
      // User can switch between sides using toggle buttons
    }

    if (product != null) {
      tShirtController.getDressColorCode(product!.name!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TShirtController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: const Text('T-Shirt Designer')),
          body: Column(
            children: [
              const SizedBox(height: 8),

              /// FRONT / BACK SWITCH
              ToggleButtons(
                isSelected: [
                  controller.currentSide == TShirtSide.front,
                  controller.currentSide == TShirtSide.back,
                ],
                onPressed: (index) {
                  controller.switchSide(
                    index == 0 ? TShirtSide.front : TShirtSide.back,
                  );
                },
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text('Front'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text('Back'),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              /// T-SHIRT AREA (with zoom and pan)
              Expanded(
                child: GestureDetector(
                  onTap: controller.deselectAll,
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 3.0,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: RepaintBoundary(
                          key: previewKey,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              _buildColoredTShirt(controller),
                              ..._buildImageLayers(controller),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              /// CONTROLS
              _bottomControls(controller),
            ],
          ),
        );
      },
    );
  }

  Widget _bottomControls(TShirtController controller) {
    final currentDesigns = controller.currentDesigns;
    final selectedDesign = controller.getSelectedDesign();

    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Choose T-Shirt Color'),
          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _colorDotList(controller)),
          ),

          const SizedBox(height: 16),

          // Show front saved indicator when on back side
          if (controller.currentSide == TShirtSide.back &&
              controller.savedFrontImage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Front side saved',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

          FilledButton.icon(
            onPressed: controller.pickDesignImage,
            icon: const Icon(Icons.upload),
            label: Text(
              controller.currentSide == TShirtSide.front
                  ? 'Upload Front Images'
                  : 'Upload Back Images',
            ),
          ),

          const SizedBox(height: 8),
          Text(
            controller.currentSide == TShirtSide.front
                ? 'Tip: Design the front side, then click "Save & Next" to design the back'
                : 'Tip: Design the back side, then click "Add to Cart" to save both sides',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),

          // Selected image controls
          if (selectedDesign != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _controlButton(Icons.remove, () {
                    final index = currentDesigns.indexOf(selectedDesign);
                    if (index != -1) controller.decreaseImageSize(index);
                  }, 'Decrease Size'),
                  _controlButton(Icons.add, () {
                    final index = currentDesigns.indexOf(selectedDesign);
                    if (index != -1) controller.increaseImageSize(index);
                  }, 'Increase Size'),
                  _controlButton(Icons.rotate_left, () {
                    final index = currentDesigns.indexOf(selectedDesign);
                    if (index != -1) controller.rotateImageLeft(index);
                  }, 'Rotate Left'),
                  _controlButton(Icons.rotate_right, () {
                    final index = currentDesigns.indexOf(selectedDesign);
                    if (index != -1) controller.rotateImageRight(index);
                  }, 'Rotate Right'),
                  _controlButton(
                    Icons.delete,
                    () {
                      final index = currentDesigns.indexOf(selectedDesign);
                      if (index != -1) controller.removeImage(index);
                    },
                    'Delete',
                    color: Colors.red,
                  ),
                ],
              ),
            ),
          ],

          // Image Gallery
          if (currentDesigns.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Uploaded Images (Tap to select):',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: currentDesigns.length,
                itemBuilder: (context, index) {
                  final design = currentDesigns[index];
                  final isSelected = design.isSelected;
                  return GestureDetector(
                    onTap: () => controller.selectImage(index),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? Colors.blue : Colors.grey,
                                width: isSelected ? 3 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                design.image!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _onNextPressed(controller),
              child: Text(
                controller.currentSide == TShirtSide.front
                    ? 'Save & Next'
                    : 'Add to Cart',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onNextPressed(TShirtController controller) async {
    try {
      // Deselect all images before capture
      controller.deselectAll();
      await Future.delayed(const Duration(milliseconds: 200));

      if (controller.currentSide == TShirtSide.front) {
        // Save front side and switch to back
        final Uint8List frontImage = await captureWidget(previewKey);
        controller.savedFrontImage = frontImage;

        debugPrint('Front Image Saved: ${frontImage.length} bytes');
        debugPrint(
          'Front Designs Count: ${controller.designs[TShirtSide.front]!.length}',
        );

        // If editing from cart and back already exists, update cart immediately
        if (cartItem != null && cartItem!.backEditedImage != null) {
          // Update cart with new front, keep existing back
          final cartController = Get.find<CartController>();
          cartController.updateCustomizedItem(
            cartItem!,
            frontEditedImage: frontImage,
            backEditedImage: cartItem!.backEditedImage,
          );

          Get.snackbar(
            'Front Updated',
            'Front side has been updated',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          );

          controller.clearSavedFrontImage();
          Get.back();
          return;
        }

        // Switch to back side first
        controller.switchSide(TShirtSide.back);

        // Show snackbar after switching
        await Future.delayed(const Duration(milliseconds: 100));
        Get.snackbar(
          'Front Saved',
          'Now design the back side',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.blue,
        );
      } else {
        // Save back side and add both to cart
        if (controller.savedFrontImage == null) {
          Get.snackbar(
            'Error',
            'Please design the front side first',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
          );
          // Switch back to front
          controller.switchSide(TShirtSide.front);
          return;
        }

        final Uint8List backImage = await captureWidget(previewKey);
        final Uint8List frontImage = controller.savedFrontImage!;

        debugPrint('Back Image Saved: ${backImage.length} bytes');
        debugPrint(
          'Back Designs Count: ${controller.designs[TShirtSide.back]!.length}',
        );

        if (product != null) {
          final cartController = Get.find<CartController>();

          if (cartItem != null) {
            // Update existing cart item
            cartController.updateCustomizedItem(
              cartItem!,
              frontEditedImage: frontImage,
              backEditedImage: backImage,
            );

            Get.snackbar(
              'Design Updated',
              'Your customized t-shirt has been updated',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.green,
            );
          } else {
            final sizeQuantityList = await showDialog<List<SizeQuantityInfo>>(
              context: context,
              builder: (context) => const SizeQuantityDialog(),
            );

            if (sizeQuantityList != null && sizeQuantityList.isNotEmpty) {
              for (SizeQuantityInfo sizeQty in sizeQuantityList) {
                cartController.addToCart(
                  product!,
                  size: sizeQty.size,
                  qty: sizeQty.quantity,
                  frontEditedImage: frontImage,
                  backEditedImage: backImage,
                );
              }

              controller.clearSavedFrontImage();
              Get.snackbar(
                'Added to Cart',
                'Your customized t-shirt has been added to cart',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
                backgroundColor: Colors.green,
              );
              if (context.mounted) {
                Get.toNamed(AppRoutes.cart, arguments: user);
              }
            } else {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Please select sizes and quantities to add to cart',
                    ),
                    backgroundColor: Colors.orange,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
              return; // Don't clear or navigate if cancelled
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error capturing images: $e');
      Get.snackbar(
        'Error',
        'Failed to capture images. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
      );
    }
  }

  Future<Uint8List> captureWidget(GlobalKey key) async {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;

    final ui.Image image = await boundary.toImage(pixelRatio: 3);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return byteData!.buffer.asUint8List();
  }

  List<Widget> _colorDotList(TShirtController controller) {
    return controller.dressColorList
        .map((c) => _colorDot(controller, c.colorCode))
        .toList();
  }

  Widget _colorDot(TShirtController c, String colorCode) {
    final clr = hexToColor(colorCode);
    final selected = c.shirtColor.value == clr.value;

    return GestureDetector(
      onTap: () => c.changeColor(clr),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: clr,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildImageLayers(TShirtController controller) {
    final designs = controller.currentDesigns;
    final List<Widget> layers = [];

    for (int i = 0; i < designs.length; i++) {
      final design = designs[i];
      if (design.image == null) continue;

      layers.add(
        Listener(
          onPointerDown: (_) {
            controller.selectImage(i);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onScaleStart: (details) => controller.onImageScaleStart(details, i),
            onScaleUpdate: (details) =>
                controller.onImageScaleUpdate(details, i),
            child: Transform.translate(
              offset: design.position,
              child: Transform.rotate(
                angle: design.rotation,
                child: Transform.scale(
                  scale: design.scale,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      border: design.isSelected
                          ? Border.all(color: Colors.blue, width: 2)
                          : null,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SizedBox(
                      width: 120,
                      height: 120,
                      child: Image.memory(design.image!, fit: BoxFit.contain),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return layers;
  }

  Widget _buildColoredTShirt(TShirtController c) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(c.shirtColor, BlendMode.srcATop),
            child: Image.asset(
              c.currentSide == TShirtSide.front
                  ? 'assets/images/t-shirt transparent.png'
                  : 'assets/images/t-shirt_back.png',
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }

  Widget _controlButton(
    IconData icon,
    VoidCallback onTap,
    String tooltip, {
    Color? color,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color ?? Colors.blue,
        elevation: 2,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  Color hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
