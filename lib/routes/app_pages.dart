import 'package:ecommerce_ui/screens/profile/order_status.dart';
import 'package:get/get.dart';

import '../custom_dress_page/custom_dress_view.dart';
import '../screens/address/address_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_details_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/order/order_summary_screen.dart';
import '../screens/order/order_success_screen.dart';
import '../screens/payment/payment_screen.dart';
import '../screens/product/dress_editor_page.dart';
import '../screens/product/edit_keychain_page.dart';
import '../screens/product/product_details_screen.dart';
import '../screens/product/product_list_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/category/category_screen.dart';
import '../routes/app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
    GetPage(name: AppRoutes.register, page: () => const RegisterScreen()),
    GetPage(name: AppRoutes.home, page: () => const HomeScreen()),
    GetPage(name: AppRoutes.category, page: () => const CategoryScreen()),
    GetPage(name: AppRoutes.editDress, page: () => const TShirtDesignerPage()),
    GetPage(name: AppRoutes.editKeyChain, page: () => const EditKeychainPage()),
    GetPage(name: AppRoutes.productList, page: () => const ProductListScreen()),
    GetPage(
      name: AppRoutes.productDetails,
      page: () => const ProductDetailsScreen(),
    ),
    GetPage(name: AppRoutes.cart, page: () => const CartScreen()),
    GetPage(name: AppRoutes.address, page: () => const AddressScreen()),
    GetPage(
      name: AppRoutes.checkoutDetails,
      page: () => const CheckoutDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.orderSummary,
      page: () => const OrderSummaryScreen(),
    ),
    GetPage(name: AppRoutes.payment, page: () => const PaymentScreen()),
    GetPage(
      name: AppRoutes.orderSuccess,
      page: () => const OrderSuccessScreen(),
    ),
    GetPage(name: AppRoutes.profile, page: () => const ProfileScreen()),
    GetPage(
      name: AppRoutes.orderStatusItems,
      page: () => const OrderStatusItems(),
    ),
    GetPage(
      name: AppRoutes.customDressPage,
      page: () => const CustomDressView(),
    ),
  ];
}
