import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/ecommerce_user.dart';
import '../../routes/app_routes.dart';
import '../../widgets/primary_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    EcommerceUser ecommerceUser = Get.arguments as EcommerceUser;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Theme
                    .of(context)
                    .colorScheme
                    .primaryContainer,
                child: Icon(
                  Icons.check,
                  size: 56,
                  color: Theme
                      .of(context)
                      .colorScheme
                      .primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Order placed!',
                style: Theme
                    .of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your items are being packed and will ship soon. Track updates from your profile.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Continue shopping',
                onPressed: () => Get.offAllNamed(AppRoutes.home),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                  label: 'View Orders',
                  onPressed: () =>
                      Get.toNamed(AppRoutes.profile, arguments: ecommerceUser)
              ),
            ],
          ),
        ),
      ),
    );
  }
}








