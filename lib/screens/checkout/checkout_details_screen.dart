import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/checkout_details_controller.dart';
import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../services/google_location_service.dart';
import '../../widgets/primary_button.dart';

class CheckoutDetailsScreen extends StatefulWidget {
  const CheckoutDetailsScreen({super.key});

  @override
  State<CheckoutDetailsScreen> createState() => _CheckoutDetailsScreenState();
}

class _CheckoutDetailsScreenState extends State<CheckoutDetailsScreen> {
  final controller = Get.find<CheckoutDetailsController>();
  EcommerceUser? ecommerceUser = Get.arguments;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  _loadDetails() {
    controller.nameController.text = ecommerceUser?.fullName ?? "";
    controller.phoneController.text = ecommerceUser?.phone ?? "";
    controller.alternatePhoneController.text =
        ecommerceUser?.additionalPhone ?? "";
    controller.emailController.text = ecommerceUser?.email ?? "";
    controller.addressController.text = ecommerceUser?.deliveryAddress ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Please enter your details to proceed',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 24),
              Obx(
                () => TextFormField(
                  controller: controller.nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter your full name',
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: controller.nameError.value.isEmpty
                        ? null
                        : controller.nameError.value,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Full name is required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => TextFormField(
                  controller: controller.phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    hintText: 'Enter your phone number',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    errorText: controller.phoneError.value.isEmpty
                        ? null
                        : controller.phoneError.value,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone number is required';
                    }
                    if (value.length != 10) {
                      return 'Enter a valid 10-digit phone number';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller.alternatePhoneController,
                decoration: InputDecoration(
                  labelText: 'Alternate Number (Optional)',
                  hintText: 'Enter your phone number',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: controller.phoneError.value.isEmpty
                      ? null
                      : controller.phoneError.value,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: controller.emailController,
                decoration: InputDecoration(
                  labelText: 'Email (Optional)',
                  hintText: 'Enter your Email Optional',
                  prefixIcon: const Icon(Icons.email),
                  // errorText: controller.phoneError.value.isEmpty
                  //     ? null
                  //     : controller.phoneError.value,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    if (!GetUtils.isEmail(value)) {
                      return 'Enter a valid email';
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),
              Obx(
                () => TextFormField(
                  controller: controller.addressController,
                  decoration: InputDecoration(
                    labelText: 'Shipping Address',
                    hintText: 'Enter your complete address',

                    suffixIcon: controller.isFetchingAddress.value
                        ? Padding(
                            padding: const EdgeInsets.all(14),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.my_location),
                            tooltip: 'Use current location',
                            onPressed:
                                //     () async {
                                //   await AddressService().fetchAddress();
                                // },
                                controller.fetchCurrentAddress,
                          ),

                    errorText: controller.addressError.value.isEmpty
                        ? null
                        : controller.addressError.value,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Continue to Order Summary',
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    bool success = await controller.saveEcommerceUser(
                      phone: controller.phoneController.text,
                      fullName: controller.nameController.text,
                      deliveryAddress: controller.addressController.text,
                      email: controller.emailController.text,
                      alternatePhone: controller.alternatePhoneController.text,
                    );
                    if (success) {
                      print("User saved successfully!");
                      Get.toNamed(
                        AppRoutes.orderSummary,
                        arguments: ecommerceUser,
                      );
                    } else {
                      print("Failed to save user.");
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
