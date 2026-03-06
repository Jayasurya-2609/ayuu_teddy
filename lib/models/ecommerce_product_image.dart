import 'dart:typed_data';
import 'dart:ui';

class ProductImage {
  final String name;
  final String image;
  final int index;
  Uint8List? bytes;

  ProductImage({
    required this.name,
    required this.image,
    required this.index,
    this.bytes,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      name: json["name"] ?? "",
      image: json["image"] ?? "",
      index: json["idx"] ?? 0,
    );
  }
}




class ProductSizeAndStock {
   String? name;
   String? size;
   double? qty;

  ProductSizeAndStock({
     this.name,
     this.size,
     this.qty,
  });

  factory ProductSizeAndStock.fromJson(Map<String, dynamic> json) {
    return ProductSizeAndStock(
      name: json["name"] ?? "",
      size: json["size"] ?? "",
      qty: json["stock_qty"] ?? 0,
    );
  }
}


class DressColorCode {
  final String colorCode;
  final String colorName;
  final int isActive;
  final int index;

  DressColorCode({
    required this.colorCode,
    required this.colorName,
    required this.isActive,
    required this.index,
  });

  factory DressColorCode.fromJson(Map<String, dynamic> json) {
    return DressColorCode(
      colorCode: json["color_code"] ?? "",
      colorName: json["color_name"] ?? "",
      isActive: json["is_active"] ?? "",
      index: json["idx"] ?? 0,
    );
  }
}


class DesignState {
  Uint8List? image;
  Offset position = Offset.zero;
  double scale = 1.0;
  double rotation = 0.0; // 🔥 NEW (radians)

  bool isSelected = false;

  Offset initialFocalPoint = Offset.zero;
  Offset initialPosition = Offset.zero;
  double initialScale = 1.0;
  double initialRotation = 0.0; // 🔥 NEW
}
