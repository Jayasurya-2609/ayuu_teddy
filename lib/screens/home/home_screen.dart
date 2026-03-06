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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final cart = Get.find<CartController>();
  final searchController = TextEditingController();
  ProductController productController = Get.put(ProductController());

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _openProduct(
    EcommerceProduct product,
    EcommerceUser user, {
    String? value,
  }) {
    if (value == "CustomDress") {
      Get.toNamed(
        AppRoutes.customDressPage,
        arguments: {"product": product, "user": user},
      );
    } else if (value == "KeyChain") {
      Get.toNamed(
        AppRoutes.editKeyChain,
        arguments: {"product": product, "user": user},
      );
    } else {
      Get.toNamed(
        AppRoutes.productDetails,
        arguments: {"product": product, "user": user},
      );
    }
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
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? phone = pref.getString("phone");
    if (phone != null) {
      await productController.getEcommerceUser(phone);
    }
    await productController.getCategories();
    await productController.loadProductList();
    await productController.getCustomizeProduct();
  }

  Future<void> _refreshLoad() async {
    await productController.getCategories();
    await productController.loadProductList();
    await productController.getCustomizeProduct();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: productController.openWhatsApp,
        backgroundColor: Colors.white,
        elevation: 6,
        shape: const CircleBorder(),
        child: Image.asset(
          'assets/images/whatsapp.jpg',
          width: 36,
          height: 36,
          fit: BoxFit.fill,
        ),
      ),

      appBar: AppBar(
        title: const Text('Ayuu Teddy'),
        actions: [
          IconButton(
            onPressed: () async {
              if (productController.customKeyChain != null) {
                _openProduct(
                  productController.customKeyChain!,
                  productController.ecommerceUser ??
                      EcommerceUser(phone: "Not Registered"),
                  value: "KeyChain",
                );
              }
            },
            icon: const Icon(Icons.edit),
          ),
          GetBuilder(
            init: productController,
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
            init: productController,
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
            init: productController,
            builder: (controller) {
              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                children: [
                  SearchField(
                    controller: searchController,
                    onChanged: (value) {
                      controller.searchText.value = value;
                      controller.filterByProduct(name: value);
                    },
                  ),
                  if (controller.searchText.value == "")
                    ..._hideWidgetsOnSearch(controller),
                  ResponsiveBuilder(
                    mobile: _ProductGrid(
                      products: controller.filteredProductsByName,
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
                      products: controller.filteredProductsByName,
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
                      products: controller.filteredProductsByName,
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
      bottomNavigationBar: GetBuilder(
        init: productController,
        builder: (controller) {
          return NavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (index) {
              if (index == 1) {
                _openCart(
                  controller.ecommerceUser ??
                      EcommerceUser(phone: "Not Registered"),
                );
              }
              // Get.toNamed(AppRoutes.cart);
              if (index == 2) {
                _openProfile(
                  controller.ecommerceUser ??
                      EcommerceUser(phone: "Not Registered"),
                );
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                label: 'Cart',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_bag),
                label: 'My Orders',
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _hideWidgetsOnSearch(ProductController controller) {
    return [
      const SizedBox(height: 20),
      BannerCarousel(
        onTapCustomKeyChain: () {
          if (productController.customKeyChain != null) {
            _openProduct(
              productController.customKeyChain!,
              controller.ecommerceUser ??
                  EcommerceUser(phone: "Not Registered"),
              value: "KeyChain",
            );
          }
        },
        onTapCustomTShirt: () {
          if (productController.customKeyChain != null) {
            _openProduct(
              productController.customKeyChain!,
              controller.ecommerceUser ??
                  EcommerceUser(phone: "Not Registered"),
              value: "CustomDress",
            );
          }
        },
      ),

      const SizedBox(height: 20),

      SectionHeader(
        title: 'Shop by category',
        actionLabel: 'View all',
        onActionPressed: () => Get.toNamed(
          AppRoutes.category,
          arguments: controller.ecommerceUser,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 60,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemBuilder: (_, index) {
            final category = controller.categoryList[index];
            return CategoryChip(
              label: category.name,
              onTap: () {
                controller.filterByCategory(category.name);
                Get.toNamed(
                  AppRoutes.productList,
                  arguments: controller.ecommerceUser,
                );
              },
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemCount: controller.categoryList.length,
        ),
      ),
      const SizedBox(height: 24),
      SectionHeader(
        title: 'Featured for you',
        // actionLabel: 'See all',
        onActionPressed: () => Get.toNamed(
          AppRoutes.productList,
          arguments: controller.ecommerceUser,
        ),
      ),
      const SizedBox(height: 12),
    ];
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
