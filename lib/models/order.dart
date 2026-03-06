import 'cart_item.dart';

class OrderSummary {
  const OrderSummary({
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.taxes,
  });

  final List<CartItem> items;
  final double subtotal;
  final double shipping;
  final double taxes;

  double get total => subtotal + shipping + taxes;
}











