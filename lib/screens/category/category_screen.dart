import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../controllers/product_controller.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../utils/icon_mapper.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    ProductController productController = Get.put(ProductController());
    final user = Get.arguments as EcommerceUser?;
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: GetBuilder(
        init: productController,
        builder: (controller) {
          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.3,
            ),
            itemCount: controller.categoryList.length,
            itemBuilder: (_, index) {
              final category = controller.categoryList[index];
              return InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  controller.filterByCategory(category.name);
                  Get.toNamed(AppRoutes.productList, arguments: user);
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        child: Icon(Icons.category_rounded),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 100,
                        child: Text(
                          category.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // const SizedBox(height: 4),
                      // Text(
                      //   'products',
                      //   style: Theme.of(context).textTheme.bodySmall,
                      // ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
