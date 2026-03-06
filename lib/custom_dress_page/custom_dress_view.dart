import 'package:ecommerce_ui/models/ecommerce_product.dart';
import 'package:ecommerce_ui/models/ecommerce_user.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/product_controller.dart';
import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../utils/icon_mapper.dart';
import '../../widgets/banner_carousel.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/product_card.dart';
import '../../widgets/responsive_builder.dart';
import '../../widgets/search_field.dart';
import '../../widgets/section_header.dart';
import '../controllers/custom_dress_controller.dart';

class CustomDressView extends StatefulWidget {
  const CustomDressView({super.key});

  @override
  State<CustomDressView> createState() => _CustomDressViewState();
}

class _CustomDressViewState extends State<CustomDressView> {
  final cart = Get.find<CartController>();
  final searchController = TextEditingController();
  CustomProductController customProductController = Get.put(
    CustomProductController(),
  );

  final args = Get.arguments;

  EcommerceProduct? product;

  EcommerceUser? user;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _openProduct(EcommerceProduct product, EcommerceUser user) {
    Get.toNamed(
      AppRoutes.productDetails,
      arguments: {"product": product, "user": user},
    );
  }

  void _openProfile(EcommerceUser user) {
    Get.toNamed(AppRoutes.profile, arguments: user);
  }

  void _openCart(EcommerceUser user) {
    Get.toNamed(AppRoutes.cart, arguments: user);
  }

  @override
  void initState() {
    super.initState();
    _onLoad();
  }

  Future<void> _onLoad() async {
    user = args["user"];
    product = args["product"];
    await customProductController.getCustomizeCategories();
    await customProductController.loadProductList();
    setState(() {});
  }

  Future<void> _refreshLoad() async {
    await customProductController.getCustomizeCategories();
    await customProductController.loadProductList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: GetBuilder(
        init: customProductController,
        builder: (controller) {
          return _floatingButton(controller);
        },
      ),

      appBar: AppBar(
        title: const Text('Customized Products'),
        actions: [
          GetBuilder(
            init: customProductController,
            builder: (controller) {
              return IconButton(
                onPressed: () {
                  _openCart(
                    controller.ecommerceUser ??
                        EcommerceUser(phone: "Not Registered"),
                  );
                },
                icon: const Icon(Icons.shopping_cart_outlined),
              );
            },
          ),
          GetBuilder(
            init: customProductController,
            builder: (controller) {
              return IconButton(
                onPressed: () {
                  _openProfile(
                    controller.ecommerceUser ??
                        EcommerceUser(phone: "Not Registered"),
                  );
                },
                icon: const Icon(Icons.person_outline),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _refreshLoad();
          },
          child: GetBuilder(
            init: customProductController,
            builder: (controller) {
              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                children: [
                  SizedBox(
                    height: 60,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (_, index) {
                        final category = controller.customCategoryList[index];
                        bool isSelected =
                            category == controller.selectedCategory;
                        return CategoryChip(
                          isSelected: isSelected,
                          label: category.name,
                          onTap: () {
                            print(isSelected);
                            if (!isSelected) {
                              controller.selectedCategory = category;
                              controller.filterByCategory(
                                categoryName: category.name,
                              );
                            } else {
                              controller.selectedCategory = null;
                              controller.filterByCategory();
                            }
                          },
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemCount: controller.customCategoryList.length,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'Customized For Your',
                    // actionLabel: 'See all',
                    onActionPressed: () => Get.toNamed(
                      AppRoutes.productList,
                      arguments: controller.ecommerceUser,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ResponsiveBuilder(
                    mobile: _ProductGrid(
                      products: controller.filteredCustomProductList,
                      onTap: (product) => _openProduct(
                        product,
                        controller.ecommerceUser ??
                            EcommerceUser(phone: "Not Registered"),
                      ),
                      onAdd: (product) {
                        cart.addToCart(product, size: "XL");
                      },
                      crossAxisCount: 2,
                    ),
                    tablet: _ProductGrid(
                      products: controller.filteredCustomProductList,
                      onTap: (product) =>
                          _openProduct(product, controller.ecommerceUser!),
                      onAdd: (product) {
                        cart.addToCart(product, size: "XL");
                        Get.snackbar(
                          'Added',
                          'Cart Item Added',
                          snackPosition: SnackPosition.TOP,
                        );
                      },
                      crossAxisCount: 3,
                    ),
                    desktop: _ProductGrid(
                      products: controller.filteredCustomProductList,
                      onTap: (product) =>
                          _openProduct(product, controller.ecommerceUser!),
                      onAdd: (product) {
                        cart.addToCart(product, size: "XL");
                        Get.snackbar(
                          'Added',
                          'Cart Item Added',
                          snackPosition: SnackPosition.TOP,
                        );
                      },
                      // => cart.addToCart(
                      //   product,
                      //   size: product.sizes.first,
                      // ),
                      crossAxisCount: 4,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _floatingButton(CustomProductController controller) {
    return controller.selectedCategory?.name != "Key Chain"
        ? FloatingActionButton.extended(
            onPressed: ProductController().openWhatsApp,
            backgroundColor: Colors.white,
            elevation: 6,
            icon: Image.asset(
              'assets/images/whatsapp.jpg', // GREEN logo
              width: 26,
              height: 26,
            ),
            label: const Text(
              'Make your Own Design',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : FloatingActionButton.extended(
            onPressed: () {
              Get.toNamed(
                AppRoutes.editKeyChain,
                arguments: {
                  "product": product,
                  "user": user ?? EcommerceUser(phone: "Not Registered"),
                },
              );
            },
            backgroundColor: Colors.white,
            elevation: 6,
            icon: Icon(Icons.edit),
            label: const Text(
              'Try Now',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.products,
    required this.onTap,
    required this.onAdd,
    required this.crossAxisCount,
  });

  final List<EcommerceProduct> products;
  final void Function(EcommerceProduct product) onTap;
  final void Function(EcommerceProduct product) onAdd;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68,
      ),
      itemCount: products.length,
      itemBuilder: (_, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          onTap: () => onTap(product),
          onAdd: () => onAdd(product),
        );
      },
    );
  }
}
