import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../constant.dart';
import '../models/banner_model.dart';
import '../models/category.dart';
import '../models/ecommerce_category.dart';
import '../models/ecommerce_product.dart';
import '../models/ecommerce_product_image.dart';
import '../models/ecommerce_user.dart';
import '../models/product.dart';

class CustomProductController extends GetxController {
  // ProductController() {
  //   selectedSize.value = product.sizes.isNotEmpty ? product.sizes.first : '';
  // }

  List<EcommerceProduct> customProductList = [];
  List<EcommerceProduct> filteredCustomProductList = [];
  List<EcommerceCategory> customCategoryList = [];
  List<ProductImage> productImageList = [];
  EcommerceUser? ecommerceUser;
  String categoryFilter = "All products";

  EcommerceCategory? selectedCategory;

  // final categories = <CategoryModel>[].obs;
  final isLoading = true.obs;

  String? searchCategory;
  String? searchProduct;

  // final Product product;
  final selectedSize = ''.obs;
  final quantity = 1.obs;

  void selectSize(String size) => selectedSize.value = size;

  void increment() => quantity.value += 1;

  void decrement() {
    if (quantity.value > 1) {
      quantity.value -= 1;
    }
  }

  onRefresh() async {
    await getProducts();
  }

  void filterByCategory({String? categoryName}) {
    if (categoryName != null) {
      filteredCustomProductList = customProductList
          .where(
            (product) =>
                product.customCategory != null &&
                product.customCategory!.toLowerCase() ==
                    categoryName.toLowerCase(),
          )
          .toList();
    } else {
      filteredCustomProductList = customProductList;
    }
    update(); // GetX UI refresh
  }

  Future<void> getProducts({
    String? categoryFiler,
    String? subCategory,
    String? productFilter,
  }) async {
    final queryParams = <String, String>{};

    if (categoryFiler != null && categoryFiler.isNotEmpty) {
      queryParams["category"] = categoryFiler;
    }

    if (subCategory != null && subCategory.isNotEmpty) {
      queryParams["subcategory"] = subCategory;
    }

    if (productFilter != null && productFilter.isNotEmpty) {
      queryParams["search"] = productFilter;
    }

    // ✅ checkbox filter
    queryParams["is_customizable"] = "1";
    queryParams["custom"] = "0";

    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_products",
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        print("Product List: $body");

        final List productsJson = body["message"]?["products"] ?? [];

        customProductList = productsJson
            .map((e) => EcommerceProduct.fromJson(e))
            .toList();

        filterByCategory();
        update();
      } else {
        print("Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<void> getCustomizeCategories() async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_custom_categories",
    );

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Categories: $data");
        List categoriesJson = data["message"]["categories"] ?? [];
        customCategoryList = categoriesJson
            .map((e) => EcommerceCategory.fromJson(e))
            .toList();
        update();
      } else {
        print("Error: ${response.body}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<void> loadProductImagesWithBytes(String productId) async {
    await getProductImages(productId);
    for (var img in productImageList) {
      img.bytes = await fetchImageWithToken(img.image);
    }
    update();
  }

  Future<void> loadProductList() async {
    await getProducts();
    for (EcommerceProduct product in customProductList) {
      if (product.mainImage != null && product.mainImage!.isNotEmpty) {
        final bytes = await fetchImageWithToken(product.mainImage!);
        product.mainImageBytes = bytes;
      }
    }
    update();
  }

  Future<void> getProductImages(String productId) async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_product_images?product_id=$productId",
    );

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        print("Product Images: $body");

        List data = body["message"]["images"] ?? [];
        productImageList = data.map((e) => ProductImage.fromJson(e)).toList();
        update();
      } else {
        print("Error: ${response.body}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<Uint8List?> fetchImageWithToken(String fileUrl) async {
    final url = Uri.parse(
      "$baseUrl/api/method/frappe.utils.file_manager.download_file?file_url=$fileUrl",
    );

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "token $apiKey:$apiSecret"},
      );

      if (response.statusCode == 200) {
        return response.bodyBytes; // REAL IMAGE BYTES 🔥
      } else {
        print("Failed to load image: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }
}
