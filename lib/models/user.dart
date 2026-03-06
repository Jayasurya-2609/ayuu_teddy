import 'order.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.avatar,
    required this.joined,
    required this.orders,
  });

  final String name;
  final String email;
  final String avatar;
  final DateTime joined;
  final List<OrderSummary> orders;
}











