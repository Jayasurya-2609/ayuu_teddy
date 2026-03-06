import 'dart:typed_data';
import 'package:ecommerce_ui/models/ecommerce_product.dart';

import 'product.dart';

class CartItem {
  CartItem({
    required this.product,
    required this.quantity,
    required this.selectedSize,
    this.frontEditedImage,
    this.backEditedImage,
  });

  final EcommerceProduct product;
  final int quantity;
  final String selectedSize;
  final Uint8List? frontEditedImage;
  final Uint8List? backEditedImage;

  // Check if this is a customized item
  bool get isCustomized => frontEditedImage != null || backEditedImage != null;

  double get total => (product.price ?? 0) * quantity;

  CartItem copyWith({
    int? quantity,
    String? selectedSize,
    Uint8List? frontEditedImage,
    Uint8List? backEditedImage,
  }) =>
      CartItem(
        product: product,
        quantity: quantity ?? this.quantity,
        selectedSize: selectedSize ?? this.selectedSize,
        frontEditedImage: frontEditedImage ?? this.frontEditedImage,
        backEditedImage: backEditedImage ?? this.backEditedImage,
      );
}


