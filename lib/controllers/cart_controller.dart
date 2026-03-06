import 'dart:typed_data';
import 'package:ecommerce_ui/models/ecommerce_product.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import '../constant.dart';
import '../models/cart_item.dart';

class CartController extends GetxController {
  final items = <CartItem>[].obs;

  bool isInCart(EcommerceProduct product, String size) {
    return items.any(
      (item) => item.product.name == product.name && item.selectedSize == size,
    );
  }

  void addToCart(
    EcommerceProduct product, {
    required String size,
    int qty = 1,
    Uint8List? frontEditedImage,
    Uint8List? backEditedImage,
  }) async {
    // For customized items, always add as new item (don't merge)
    if (frontEditedImage != null || backEditedImage != null) {
      items.add(
        CartItem(
          product: product,
          quantity: qty,
          selectedSize: size,
          frontEditedImage: frontEditedImage,
          backEditedImage: backEditedImage,
        ),
      );
    } else {
      final index = items.indexWhere(
        (item) =>
            item.product.name == product.name &&
            item.selectedSize == size &&
            !item.isCustomized, // Only merge non-customized items
      );
      if (index == -1) {
        items.add(
          CartItem(product: product, quantity: qty, selectedSize: size),
        );
      } else {
        final current = items[index];
        items[index] = current.copyWith(quantity: current.quantity + qty);
      }
    }
    Fluttertoast.showToast(
      msg: "🛒   Cart Updated Successfully",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: 14,
    );
  }

  void updateCustomizedItem(
    CartItem item, {
    Uint8List? frontEditedImage,
    Uint8List? backEditedImage,
  }) {
    final index = items.indexOf(item);
    if (index != -1) {
      items[index] = item.copyWith(
        frontEditedImage: frontEditedImage ?? item.frontEditedImage,
        backEditedImage: backEditedImage ?? item.backEditedImage,
      );
    }
  }

  void updateQuantity(CartItem item, int qty) {
    if (qty <= 0) {
      items.remove(item);
    } else {
      final index = items.indexOf(item);
      if (index != -1) {
        items[index] = item.copyWith(quantity: qty);
      }
    }
  }

  void removeItem(CartItem item) => items.remove(item);

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);

  double get shipping => 0;

  // items.isEmpty ? 0 : shippingCharges;

  double get taxes => 0;

  // subtotal * taxCharges;

  double get total => subtotal + shipping + taxes;

  void clear() => items.clear();
}
