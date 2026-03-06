import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

enum KeychainShape { square, circle }

class KeychainEditController extends GetxController {
  KeychainShape selectedShape = KeychainShape.square;
  Uint8List? selectedImage;
  final ImagePicker _picker = ImagePicker();

  final TransformationController transformController =
      TransformationController();

  void resetTransform() {
    transformController.value = Matrix4.identity();
  }

  void changeShape(KeychainShape shape) {
    selectedShape = shape;
    resetTransform();
    update();
  }

  Future<void> pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (image != null) {
      selectedImage = await image.readAsBytes();
      update();
    }
  }

  Future<Uint8List?> exportKeychainBytes(GlobalKey key) async {
    try {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final image = await boundary.toImage(pixelRatio: 3);

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) return null;

      return byteData.buffer.asUint8List();
    } catch (e) {
      print("Export error: $e");
      return null;
    }
  }
}
