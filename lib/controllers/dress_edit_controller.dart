import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import '../constant.dart';
import '../models/ecommerce_product_image.dart';

enum TShirtSide { front, back }

class TShirtController extends GetxController {
  Color shirtColor = Colors.white;
  TShirtSide currentSide = TShirtSide.front;

  List<DressColorCode> dressColorList = [];

  // Temporary storage for captured front image
  Uint8List? savedFrontImage;

  // Map of side to list of design states (each image has its own state)
  final Map<TShirtSide, List<DesignState>> designs = {
    TShirtSide.front: [],
    TShirtSide.back: [],
  };

  List<DesignState> get currentDesigns => designs[currentSide]!;

  void clearSavedFrontImage() {
    savedFrontImage = null;
    update();
  }

  void switchSide(TShirtSide side) {
    currentSide = side;
    // Deselect all when switching sides
    deselectAll();
    update();
  }

  void changeColor(Color color) {
    shirtColor = color;
    update();
  }

  Future<void> pickDesignImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result == null || result.files.isEmpty) return;

    for (var file in result.files) {
      Uint8List? bytes;

      if (kIsWeb) {
        bytes = file.bytes;
      } else {
        final path = file.path;
        if (path != null) bytes = await File(path).readAsBytes();
      }

      if (bytes != null) {
        bytes = await resizeImage(bytes);
        final design = DesignState();
        design.image = bytes;
        design.position = Offset.zero;
        design.scale = 1.0;
        design.rotation = 0.0;
        design.isSelected = true;
        designs[currentSide]!.add(design);
      }
    }

    update();
  }

  void removeImage(int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      designs[currentSide]!.removeAt(index);
      update();
    }
  }

  void selectImage(int index) {
    deselectAll();
    if (index >= 0 && index < designs[currentSide]!.length) {
      designs[currentSide]![index].isSelected = true;
      update();
    }
  }

  void deselectAll() {
    for (var designList in designs.values) {
      for (var design in designList) {
        design.isSelected = false;
      }
    }
    update();
  }

  DesignState? getSelectedDesign() {
    for (var design in designs[currentSide]!) {
      if (design.isSelected) return design;
    }
    return null;
  }

  void onImageScaleStart(ScaleStartDetails details, int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      final d = designs[currentSide]![index];
      d.initialFocalPoint = details.focalPoint;
      d.initialPosition = d.position;
      d.initialScale = d.scale;
      d.initialRotation = d.rotation;
    }
  }

  void onImageScaleUpdate(ScaleUpdateDetails details, int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      final d = designs[currentSide]![index];
      d.position = d.initialPosition + (details.focalPoint - d.initialFocalPoint);
      d.scale = (d.initialScale * details.scale).clamp(0.3, 5.0);
      d.rotation = d.initialRotation + details.rotation;
      update();
    }
  }

  void increaseImageSize(int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      final d = designs[currentSide]![index];
      d.scale = (d.scale + 0.1).clamp(0.3, 5.0);
      update();
    }
  }

  void decreaseImageSize(int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      final d = designs[currentSide]![index];
      d.scale = (d.scale - 0.1).clamp(0.3, 5.0);
      update();
    }
  }

  void rotateImageLeft(int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      final d = designs[currentSide]![index];
      d.rotation -= 0.1;
      update();
    }
  }

  void rotateImageRight(int index) {
    if (index >= 0 && index < designs[currentSide]!.length) {
      final d = designs[currentSide]![index];
      d.rotation += 0.1;
      update();
    }
  }

  Future<Uint8List> resizeImage(Uint8List bytes, {int maxWidth = 1024}) async {
    final decoded = img.decodeImage(bytes)!;
    final resized = img.copyResize(
      decoded,
      width: decoded.width > maxWidth ? maxWidth : decoded.width,
    );
    return Uint8List.fromList(img.encodePng(resized));
  }

  Future<void> getDressColorCode(String productId) async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_product_colors?product_id=$productId",
    );

    final response = await http.get(
      url,
      headers: {
        "Accept": "application/json",
        "Authorization": "token $apiKey:$apiSecret",
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final data = body["message"]["images"] ?? [];
      dressColorList = data
          .map<DressColorCode>((e) => DressColorCode.fromJson(e))
          .toList();
      update();
    }
  }
}
