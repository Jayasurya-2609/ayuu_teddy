import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constant.dart';
import '../services/google_location_service.dart';

class CheckoutDetailsController extends GetxController {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController alternatePhoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  final nameError = ''.obs;
  final phoneError = ''.obs;
  final addressError = ''.obs;
  final emailError = ''.obs;
  final alterPhoneError = ''.obs;
  RxBool isFetchingAddress = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    alternatePhoneController.dispose();
    emailController.dispose();
    super.onClose();
  }

  bool validate() {
    bool isValid = true;

    if (nameController.text.trim().isEmpty) {
      nameError.value = 'Name is required';
      isValid = false;
    } else {
      nameError.value = '';
    }

    if (phoneController.text.trim().isEmpty) {
      phoneError.value = 'Phone number is required';
      isValid = false;
    } else if (!_isValidPhone(phoneController.text.trim())) {
      phoneError.value = 'Please enter a valid phone number';
      isValid = false;
    } else {
      phoneError.value = '';
    }

    if (addressController.text.trim().isEmpty) {
      addressError.value = 'Address is required';
      isValid = false;
    } else {
      addressError.value = '';
    }

    return isValid;
  }

  bool _isValidPhone(String phone) {
    // Basic phone validation - accepts digits, spaces, +, -, and parentheses
    final phoneRegex = RegExp(r'^[\d\s\+\-\(\)]{10,}$');
    return phoneRegex.hasMatch(phone.replaceAll(RegExp(r'\s'), ''));
  }

  String get name => nameController.text.trim();

  String get phone => phoneController.text.trim();

  String get address => addressController.text.trim();

  Future<bool> saveEcommerceUser({
    required String phone,
    required String fullName,
    required String deliveryAddress,
    String? email,
    String? alternatePhone,
  }) async {
    final url = Uri.parse(
      "$baseUrl/api/method/my_api_app.api_methods.ecommerce.save_ecommerce_user",
    );

    try {
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: {
          "phone": phone,
          "full_name": fullName,
          "delivery_address_1": deliveryAddress,
          if (email != null) "email": email,
          if (alternatePhone != null) "additional_phone_number": alternatePhone,
        },
      );
      print("SAVE USER RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // success statuses = updated / created
        if (data["message"]["status"] == "updated" ||
            data["message"]["status"] == "created") {
          SharedPreferences pref = await SharedPreferences.getInstance();
          pref.setString("phone", phone);
          return true;
        }
        return false;
      } else {
        print("ERROR: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Exception: $e");
      return false;
    }
  }

  Future<void> fetchCurrentAddress() async {
    try {
      isFetchingAddress.value = true;
      if (kIsWeb) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        print("position: $position");

        await _getAddressFromPosition(position);
        return;
      }

      // 📱 MOBILE HANDLING
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        addressError.value = 'Location services are disabled';
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        addressError.value = 'Location permission permanently denied';
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      await _getAddressFromPosition(position);

      addressError.value = '';
    } catch (e) {
      print("error $e");
      addressError.value = 'Failed to fetch address';
    } finally {
      isFetchingAddress.value = false;
    }
  }

  Future<void> _getAddressFromPosition(Position position) async {
    final address = await AddressService.getAddress(
      lat: position.latitude,
      lng: position.longitude,
    );

    if (address != null) {
      addressController.text = address;
    } else {
      addressError.value = 'Address not found';
    }
  }

  // Future<void> _getAddressFromPositionAndroidIos(Position position) async {
  //   print("pos${position}");
  //   List<Placemark> placemarks = await placemarkFromCoordinates(
  //     position.latitude,
  //     position.longitude,
  //   );
  //   print("placemarks$placemarks");
  //   if (placemarks.isEmpty) {
  //     addressError.value = 'Address not found';
  //     return;
  //   }
  //
  //   Placemark place = placemarks.first;
  //
  //   final street = place.street ?? '';
  //   final subLocality = place.subLocality ?? '';
  //   final locality = place.locality ?? '';
  //   final admin = place.administrativeArea ?? '';
  //   final postalCode = place.postalCode ?? '';
  //   final country = place.country ?? '';
  //
  //   addressController.text = [
  //     street,
  //     subLocality,
  //     locality,
  //     admin.isNotEmpty ? '$admin - $postalCode' : postalCode,
  //     country,
  //   ].where((e) => e.isNotEmpty).join(', ');
  // }
}
