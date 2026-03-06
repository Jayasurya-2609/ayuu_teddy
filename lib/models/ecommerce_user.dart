class EcommerceUser {
  final String phone;
  final String? fullName;
  final String? deliveryAddress;
  final String? email;
  final String? additionalPhone;

  EcommerceUser({
    required this.phone,
    this.fullName,
    this.deliveryAddress,
    this.email,
    this.additionalPhone,
  });

  factory EcommerceUser.fromJson(Map<String, dynamic> json) {
    return EcommerceUser(
      phone: json["phone"] ?? "",
      fullName: json["full_name"],
      deliveryAddress: json["delivery_address_1"],
      email: json["email"],
      additionalPhone: json["additional_phone_number"],
    );
  }
}
