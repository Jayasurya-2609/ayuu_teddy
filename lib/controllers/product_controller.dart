import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../constant.dart';
import '../models/banner_model.dart';
import '../models/category.dart';
import '../models/ecommerce_category.dart';
import '../models/ecommerce_product.dart';
import '../models/ecommerce_product_image.dart';
import '../models/ecommerce_user.dart';
import '../models/product.dart';

class ProductController extends GetxController {
  // ProductController() {
  //   selectedSize.value = product.sizes.isNotEmpty ? product.sizes.first : '';
  // }

  List<EcommerceProduct> productList = [];
  List<EcommerceProduct> customProductList = [];
  EcommerceProduct? customTShirt;
  EcommerceProduct? customKeyChain;
  List<EcommerceProduct> filteredProductsByName = [];
  List<EcommerceProduct> filteredProductByCategory = [];
  List<EcommerceProduct> filteredProductByCustomCategory = [];
  List<EcommerceCategory> categoryList = [];
  List<EcommerceCategory> customCategoryList = [];
  List<ProductImage> productImageList = [];
  List<ProductSizeAndStock> productSizeStock = [];
  List<DressColorCode> dressColorList = [];
  EcommerceUser? ecommerceUser;
  String categoryFilter = "All products";

  final banners = <BannerModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final featuredProducts = <Product>[].obs;
  final allProducts = <Product>[].obs;
  final searchText = ''.obs;
  final isLoading = true.obs;

  String? searchCategory;
  String? searchProduct;

  // final Product product;
  ProductSizeAndStock selectedSize = ProductSizeAndStock();
  final quantity = 1.obs;

  void selectSize(ProductSizeAndStock size) {
    if (size.qty != null && size.qty! > 0) {
      selectedSize = size;
    } else {
      Fluttertoast.showToast(
        msg: "Out Of Stock",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black87,
        textColor: Colors.white,
        fontSize: 14,
      );
    }
    update();
  }

  void increment() {
    if (selectedSize.qty == null) {
      Fluttertoast.showToast(
        msg: "Please Select Size First",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black87,
        textColor: Colors.white,
        fontSize: 14,
      );
    } else {
      if (selectedSize.qty! > quantity.value) {
        quantity.value += 1;
      } else {
        Fluttertoast.showToast(
          msg:
              "Available Stock For ${selectedSize.size} Size Only ${selectedSize.qty}",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black87,
          textColor: Colors.white,
          fontSize: 14,
        );
      }
    }
  }

  void decrement() {
    if (quantity.value > 1) {
      quantity.value -= 1;
    }
  }

  onRefresh() async {
    await getProducts();
  }

  void filterByProduct({String? name}) {
    if (name == null || name.trim().isEmpty) {
      filteredProductsByName = List.from(productList);
      update();
      return;
    }

    final query = name.toLowerCase().trim();

    filteredProductsByName = productList.where((product) {
      return product.name != null &&
          product.name!.toLowerCase().contains(query);
    }).toList();

    update();
  }

  void filterByCategory(String categoryName) {
    filteredProductByCategory = productList
        .where(
          (product) =>
              product.category != null &&
              product.category!.toLowerCase() == categoryName.toLowerCase(),
        )
        .toList();

    update(); // GetX UI refresh
  }

  void filterByCustomCategory(String categoryName) {
    filteredProductByCustomCategory = customProductList
        .where(
          (product) =>
              product.category != null &&
              product.category!.toLowerCase() == categoryName.toLowerCase(),
        )
        .toList();

    update(); // GetX UI refresh
  }

  List<Product> get filteredProducts {
    final query = searchText.value.trim().toLowerCase();
    if (query.isEmpty) return featuredProducts;
    return allProducts
        .where(
          (p) =>
              p.name.toLowerCase().contains(query) ||
              p.category.toLowerCase().contains(query) ||
              p.tags.any((tag) => tag.toLowerCase().contains(query)),
        )
        .take(8)
        .toList();
  }

  Future<void> getEcommerceUser(String phone) async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_ecommerce_user?phone=$phone",
    );

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
      );

      print("USER FETCH RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["message"]["status"] == "success") {
          ecommerceUser = EcommerceUser.fromJson(json["message"]["data"]);
          update();
        } else {}
      }
    } catch (e) {
      print("Exception: $e");
    }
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
    queryParams["is_customizable"] = "0";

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

        productList = productsJson
            .map((e) => EcommerceProduct.fromJson(e))
            .toList();

        filterByProduct();
        update();
      } else {
        print("Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<void> getCustomizedProducts({
    String? categoryFiler,
    String? productFilter,
  }) async {
    final queryParams = <String, String>{};

    if (categoryFiler != null && categoryFiler.isNotEmpty) {
      queryParams["category"] = categoryFiler;
    }

    if (productFilter != null && productFilter.isNotEmpty) {
      queryParams["search"] = productFilter;
    }

    // ✅ checkbox filter
    queryParams["is_customizable"] = "1";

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
        // filterByProduct();
        update();
      } else {
        print("Error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      print("Exception: $e");
    }
  }

  Future<void> getCategories() async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_categories",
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
        categoryList = categoriesJson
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

  Future<void> loadSizeAndStock() async {}

  Future<void> loadProductList() async {
    await getProducts();
    for (EcommerceProduct product in productList) {
      if (product.mainImage != null && product.mainImage!.isNotEmpty) {
        final bytes = await fetchImageWithToken(product.mainImage!);
        product.mainImageBytes = bytes;
      }
    }
    update();
  }

  Future<void> getCustomizeProduct() async {
    List<EcommerceProduct> productList = [];
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_customize_product",
    );

    try {
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
        body: jsonEncode({
          "names": ["Custom T-Shirt", "CUSTOM KEY CHAIN"],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["message"]["status"] == "success") {
          final List list = data["message"]["products"];
          productList = list.map((e) => EcommerceProduct.fromJson(e)).toList();
          customTShirt = productList.firstWhereOrNull(
            (element) => element.name == "Custom T-Shirt",
          );
          customKeyChain = productList.firstWhereOrNull(
            (element) => element.name == "CUSTOM KEY CHAIN",
          );
        }
      }
    } catch (e) {
      print("Get Customize Products Error: $e");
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

  Future<void> getSizeAndStock(String productId) async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_size_stock_qty?product_id=$productId",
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
        print("values: $body");

        List data = body["message"]["stocks"] ?? [];
        productSizeStock = data
            .map((e) => ProductSizeAndStock.fromJson(e))
            .toList();
        print("val${productSizeStock}");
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

  Future<void> openWhatsApp() async {
    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(whatsappDefaultMsg)}",
    );

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      Fluttertoast.showToast(
        msg: "WhatsApp not installed",
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }
}
