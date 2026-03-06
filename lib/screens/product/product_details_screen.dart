import 'dart:typed_data';

import 'package:ecommerce_ui/models/ecommerce_product.dart';
import 'package:ecommerce_ui/models/ecommerce_product_image.dart';
import 'package:ecommerce_ui/models/ecommerce_user.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../constant.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/product_controller.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quantity_stepper.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  ProductController productController = Get.put(ProductController());

  final args = Get.arguments;

  EcommerceProduct? product;
  EcommerceUser? user;

  @override
  void initState() {
    super.initState();
    _load();
    _loadImages();
  }

  _load() {
    user = args["user"];
    product = args["product"];
    setState(() {});
  }

  Future<void> _loadImages() async {
    if (product != null) {
      productController.selectedSize = ProductSizeAndStock();
      productController.quantity.value = 1;
      await productController.loadProductImagesWithBytes(product!.name!);
      await productController.getSizeAndStock(product!.name!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.name ?? "--"),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.cart, arguments: user),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: GetBuilder(
          init: productController,
          builder: (controller) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: controller.productImageList.isEmpty
                        ? Image.asset(
                            "assets/images/paceholder.png",
                            fit: BoxFit.cover,
                          )
                        : PageView(
                            children: controller.productImageList.map((img) {
                              return (img.bytes == null)
                                  ? Center(
                                      child: Text(
                                        "Loading...",
                                        style: TextStyle(fontSize: 24),
                                      ),
                                    )
                                  : Image.memory(img.bytes!, fit: BoxFit.cover);
                            }).toList(),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product?.name ?? "--",
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Chip(
                      avatar: const Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.amber,
                      ),
                      label: Text("5"),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product?.category ?? "--",
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 12),
                Text(
                  '₹${(product?.price ?? 0).toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Select size',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                controller.productSizeStock.isEmpty
                    ? Text(
                        "Stock Not Available",
                        style: TextStyle(color: Colors.red),
                      )
                    : Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: controller.productSizeStock.map((size) {
                          return ChoiceChip(
                            label: Text(size.size ?? ""),
                            selected: controller.selectedSize.name == size.name,
                            onSelected: (_) => controller.selectSize(size),
                          );
                        }).toList(),
                      ),

                const SizedBox(height: 24),
                Text(
                  'Quantity',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Obx(
                  () => QuantityStepper(
                    value: controller.quantity.value,
                    onChanged: (value) {
                      if (value > controller.quantity.value) {
                        controller.increment();
                      } else {
                        controller.decrement();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  product?.description ?? "---",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Add to cart',
                        onPressed: () {
                          if (product != null) {
                            if (controller.selectedSize.size != null) {
                              cart.addToCart(
                                product!,
                                size: controller.selectedSize.size!,
                                qty: controller.quantity.value,
                              );
                              // Get.snackbar(
                              //   'Added',
                              //   '${product!.name} added to cart',
                              //   snackPosition: SnackPosition.BOTTOM,
                              // );
                            } else {
                              Fluttertoast.showToast(
                                msg: "Select Size",
                                toastLength: Toast.LENGTH_LONG,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.black87,
                                textColor: Colors.white,
                                fontSize: 14,
                              );
                            }
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Buy Now',
                        onPressed: () {
                          if (product != null) {
                            if (controller.selectedSize.size != null) {
                              cart.addToCart(
                                product!,
                                size: controller.selectedSize.size!,
                                qty: controller.quantity.value,
                              );
                              Get.toNamed(AppRoutes.cart, arguments: user);
                            } else {
                              Fluttertoast.showToast(
                                msg: "Select Size",
                                toastLength: Toast.LENGTH_LONG,
                                gravity: ToastGravity.BOTTOM,
                                backgroundColor: Colors.black87,
                                textColor: Colors.white,
                                fontSize: 14,
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
