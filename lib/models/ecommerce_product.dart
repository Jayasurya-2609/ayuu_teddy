import 'dart:typed_data';

class EcommerceProduct {
  final String? name;
  final String? productName;
  final String? description;
  final String? category;
  final String? customCategory;
  final String? subcategory;
  final String? mainImage;
  final double? price;
  final double? discountPrice;
  final int? stockQty;
  final int? isCustomizable;
  final String? uom;
  final String? image;
  Uint8List? mainImageBytes;

  EcommerceProduct({
    this.name,
    this.productName,
    this.description,
    this.category,
    this.subcategory,
    this.mainImage,
    this.price,
    this.discountPrice,
    this.stockQty,
    this.uom,
    this.image,
    this.mainImageBytes,
    this.isCustomizable,
    this.customCategory,
  });

  factory EcommerceProduct.fromJson(Map<String, dynamic> json) {
    return EcommerceProduct(
      name: json["name"] ?? "",
      productName: json["product_name"] ?? "",
      customCategory: json["customize_categroy"],
      description: json["discription"],
      category: json["category"] ?? "",
      subcategory: json["subcategory"],
      mainImage: json["main_image"],
      price: double.tryParse(json["price"].toString()) ?? 0.0,
      discountPrice: double.tryParse(json["discount_price"].toString()) ?? null,
      stockQty: int.tryParse(json["stock_qty"].toString()) ?? 0,
      uom: json["uom"] ?? "",
      image: json["main_image"] ?? "",
      isCustomizable: json["is_customizable"] ?? "",
    );
  }
}
