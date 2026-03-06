import 'package:get/get.dart';

import '../models/order.dart';
import '../models/user.dart';

class ProfileController extends GetxController {
  late final UserProfile user;

  @override
  void onInit() {
    super.onInit();
    user = UserProfile(
      name: 'Alex Mercer',
      email: 'alex.mercer@example.com',
      avatar: 'https://i.pravatar.cc/150?img=3',
      joined: DateTime(2021, 5, 12),
      orders: [
        OrderSummary(
          items: const [],
          subtotal: 249.0,
          shipping: 12.0,
          taxes: 19.92,
        ),
      ],
    );
  }
}











