import 'package:get/get.dart';

import '../controllers/address_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/checkout_details_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/order_controller.dart';
import '../controllers/profile_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(CartController(), permanent: true);
    Get.put(AddressController(), permanent: true);
    Get.put(CheckoutDetailsController(), permanent: true);
    Get.put(ProfileController(), permanent: true);
    Get.put(OrderController(), permanent: true);
  }
}



