import 'package:ecommerce_ui/models/ecommerce_product.dart';
import 'package:ecommerce_ui/models/ecommerce_user.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/product_controller.dart';
import '../../routes/app_routes.dart';
import '../../widgets/product_card.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    EcommerceUser? user = Get.arguments;
    ProductController productController = Get.put(ProductController());

    return Scaffold(
      appBar: AppBar(
        title: GetBuilder(
          init: productController,
          builder: (controller) => Text(controller.categoryFilter),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              Get.toNamed(AppRoutes.cart, arguments: user);
            },
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
        ],
      ),
      body: GetBuilder(
        init: productController,
        builder: (controller) {
          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.68,
            ),
            itemCount: controller.filteredProductByCategory.length,
            itemBuilder: (_, index) {
              EcommerceProduct product =
                  controller.filteredProductByCategory[index];
              return ProductCard(
                product: product,
                onTap: () => Get.toNamed(
                  AppRoutes.productDetails,
                  arguments: {"user": user, "product": product},
                ),
                onAdd: () => cart.addToCart(product, size: "XL"),
              );
            },
          );
        },
      ),
    );
  }
}
