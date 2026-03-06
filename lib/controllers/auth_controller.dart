import 'package:get/get.dart';

class AuthController extends GetxController {
  final isLoggedIn = false.obs;

  void login(String email, String password) {
    // Mock login delay
    Future.delayed(const Duration(milliseconds: 600), () {
      isLoggedIn.value = true;
    });
  }

  void logout() => isLoggedIn.value = false;
}









