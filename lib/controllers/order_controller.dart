import 'dart:typed_data';

import 'package:ecommerce_ui/models/cart_item.dart';
import 'package:ecommerce_ui/models/ecommerce_user.dart';
import 'package:get/get.dart';

import '../constant.dart';
import '../models/ecommerce_order.dart';
import '../models/order.dart';
import 'cart_controller.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class OrderController extends GetxController {
  final CartController cartController = Get.find<CartController>();

  OrderSummary get summary => OrderSummary(
    items: cartController.items.toList(),
    subtotal: cartController.subtotal,
    shipping: cartController.shipping,
    taxes: cartController.taxes,
  );

  Future<bool?> placeOrder({
    required OrderSummary orderSummary,
    required String phone,
    required String paymentType,
    Uint8List? screenShoot,
  }) async {
    if (orderSummary.items.isEmpty) {
      return false;
    }
    String userPhone = phone;
    String totalAmount = (orderSummary.total).toString();
    String paymentStatus = "Pending";
    String paymentMode = paymentType;
    String deliveryStatus = "Processing";

    // 1️⃣ Generate custom order ID
    String orderId = generateOrderId();

    print("Order ID: $orderId");
    print(userPhone);
    print(totalAmount);

    List<Map<String, dynamic>> itemsList = [];

    Uint8List? frontImage;
    Uint8List? backImage;

    for (var item in orderSummary.items) {
      frontImage ??= item.frontEditedImage;
      backImage ??= item.backEditedImage;

      itemsList.add({
        "product_id": item.product.name,
        "quantity": item.quantity,
        "size": item.selectedSize,
        "actual_price": item.total,
        "selling_price": item.total,
        "discount_price": "0",
        "total_amount": item.total,
      });
    }

    print(itemsList);

    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.place_ecommerce_order",
    );

    try {
      var request = http.MultipartRequest("POST", url);
      request.headers["Authorization"] = "token $apiKey:$apiSecret";
      DateTime futureDate = DateTime.now().add(const Duration(days: 4));
      String afterFourDays =
          "${futureDate.year}-${futureDate.month.toString().padLeft(2, '0')}-${futureDate.day.toString().padLeft(2, '0')}";
      String formattedDate =
          "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";

      request.fields["order_id"] = orderId;
      request.fields["company"] = companyName;
      request.fields["date"] = formattedDate;
      request.fields["user_phone"] = userPhone;
      request.fields["total_amount"] = totalAmount;
      request.fields["payment_status"] = paymentStatus;
      request.fields["payment_mode"] = paymentMode;
      request.fields["delivery_status"] = deliveryStatus;
      request.fields["expected_delivery_date"] = afterFourDays;

      // 4️⃣ Convert items to JSON
      request.fields["items"] = jsonEncode(itemsList);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      print("ORDER RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body["message"]["status"] == "success") {
          final String docname = body["message"]["order_id"];

          // if()

          final List<Map<String, dynamic>> itemsPayload = orderSummary.items
              .where((item) => item.product.name != "CUSTOM KEY CHAIN")
              .map(
                (item) => {
                  "product": item.product.name,
                  "size": item.selectedSize,
                  "qty": item.quantity,
                },
              )
              .toList();

          if (itemsPayload.isNotEmpty) {
            await updateStockBulk(items: itemsPayload);
          }

          if (screenShoot != null) {
            await uploadImageBytesToERPNext(
              imageBytes: screenShoot,
              fileFieldName: "payment_screen_shot",
              fileName: "payment_${orderId}_p.png",
              docname: docname,
              doctype: "Ecommerce Order",
            );
          }

          if (frontImage != null) {
            String? v1 = await uploadImageBytesToERPNext(
              imageBytes: frontImage,
              fileFieldName: "image_1",
              fileName: "front_${orderId}_f.png",
              docname: docname,
              doctype: "Ecommerce Order",
            );
            print(v1);
          }

          if (backImage != null) {
            String? v2 = await uploadImageBytesToERPNext(
              imageBytes: backImage,
              fileName: "back_${orderId}_b.png",
              doctype: "Ecommerce Order",
              docname: docname,
              fileFieldName: "back_image",
            );
            print(v2);
          }
          return true;
        }
      }
      return null;
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }

  Future<bool> updateStockBulk({
    required List<Map<String, dynamic>> items,
  }) async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.update_product_stock_bulk",
    );

    try {
      var request = http.MultipartRequest("POST", url);

      request.headers["Authorization"] = "token $apiKey:$apiSecret";

      request.fields["items"] = jsonEncode(items);

      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(body);
        return data["message"]["status"] == "success";
      } else {
        throw "Server error ${response.statusCode}";
      }
    } catch (e) {
      print("Bulk stock update error: $e");
      rethrow;
    }
  }

  Future<String?> uploadImageBytesToERPNext({
    required Uint8List imageBytes,
    required String fileName,
    required String doctype,
    required String docname,
    required String fileFieldName,
    bool isPrivate = false,
    String folder = 'Home',
  }) async {
    try {
      final uploadUrl = Uri.parse("$baseUrl/api/method/upload_file");

      final request = http.MultipartRequest('POST', uploadUrl)
        ..headers["Authorization"] = "token $apiKey:$apiSecret"
        ..fields['doctype'] = doctype
        ..fields['docname'] = docname
        ..fields['file_url_field'] = fileFieldName
        ..fields['is_private'] = isPrivate ? '1' : '0'
        ..fields['folder'] = folder
        ..files.add(
          http.MultipartFile.fromBytes('file', imageBytes, filename: fileName),
        );

      final response = await request.send();

      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(respStr);
        final uploadedUrl = data['message']['file_url'];
        print("✅ Uploaded: $uploadedUrl");
        return uploadedUrl;
      } else {
        print("❌ Upload failed: ${response.statusCode}");
        print(respStr);
        return null;
      }
    } catch (e) {
      print("❌ Upload exception: $e");
      return null;
    }
  }

  Future<List<EcommerceOrder>> getEcommerceOrders({
    String? userPhone,
    String? orderId,
  }) async {
    try {
      // Base URL
      String url =
          "$baseUrl/api/method/my_api_app.api_methods.ecommerce.get_ecommerce_orders";

      // Add query params
      if (userPhone != null) {
        url += "?user_phone=$userPhone";
      } else if (orderId != null) {
        url += "?order_id=$orderId";
      }

      final uri = Uri.parse(url);

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
      );

      print("GET ORDERS RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["message"]["status"] == "success") {
          List data = json["message"]["data"] ?? [];
          var value = data
              .map((orderJson) => EcommerceOrder.fromJson(orderJson))
              .toList();
          return value;
        }
      }

      return [];
    } catch (e) {
      print("Orders fetch failed: $e");
      return [];
    }
  }

  String generateOrderId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (1000 + (DateTime.now().microsecond % 9000)).toString();
    return "ORD-$timestamp-$random";
  }
}
