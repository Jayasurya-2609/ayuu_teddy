import 'dart:typed_data';

class EcommerceOrder {
  final String orderId;
  final String userPhone;
  final double totalAmount;
  final String? paymentStatus;
  final String? paymentMode;
  final String? expectedDeliveryDate;
  final String? trackingNo;
  final String? courierName;
  final String? deliveryStatus;
  final String? userName;
  final String? userAddress;
  final String? userEmail;
  final String creation;
  final List<OrderItem> items;

  EcommerceOrder({
    required this.orderId,
    required this.userPhone,
    required this.totalAmount,
    this.paymentStatus,
    this.paymentMode,
    this.expectedDeliveryDate,
    this.deliveryStatus,
    required this.creation,
    required this.items,
    this.trackingNo,
    this.courierName,
    this.userName,
    this.userAddress,
    this.userEmail,
  });

  factory EcommerceOrder.fromJson(Map<String, dynamic> json) {
    return EcommerceOrder(
      orderId: json['order_id'],
      userPhone: json['user_phone'],
      userName: json['full_name'],
      userAddress: json['delivery_address_1'],
      userEmail: json['email'],
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      paymentStatus: json['payment_status'],
      paymentMode: json['payment_mode'],
      expectedDeliveryDate: json['expected_delivery_date'],
      deliveryStatus: json['delivery_status'],
      creation: json['creation'],
      trackingNo: json['tracking_number'],
      courierName: json['courier_name'],
      items: (json['items'] as List<dynamic>)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
    );
  }
}

class OrderItem {
  final String productId;
  final String uom;
  final String? image;
  final String? size;
  Uint8List? imageBytes;
  final double quantity;
  final double actualPrice;
  final double sellingPrice;
  final double discountPrice;
  final double totalAmount;

  OrderItem({
    required this.productId,
    required this.uom,
    this.image,
    this.size,
    this.imageBytes,
    required this.quantity,
    required this.actualPrice,
    required this.sellingPrice,
    required this.discountPrice,
    required this.totalAmount,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'] ?? '',
      image: json['main_image'],
      uom: json['uom'] ?? '',
      size: json['size'],
      quantity: (json['quantity'] ?? 0).toDouble(),
      actualPrice: (json['actual_price'] ?? 0).toDouble(),
      sellingPrice: (json['selling_price'] ?? 0).toDouble(),
      discountPrice: (json['discount_price'] ?? 0).toDouble(),
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
    );
  }
}
