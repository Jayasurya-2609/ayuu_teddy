class Address {
  const Address({
    required this.id,
    required this.label,
    required this.recipient,
    required this.phone,
    required this.line1,
    required this.line2,
    required this.city,
    required this.state,
    required this.zip,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String recipient;
  final String phone;
  final String line1;
  final String line2;
  final String city;
  final String state;
  final String zip;
  final bool isDefault;

  Address copyWith({bool? isDefault}) => Address(
    id: id,
    label: label,
    recipient: recipient,
    phone: phone,
    line1: line1,
    line2: line2,
    city: city,
    state: state,
    zip: zip,
    isDefault: isDefault ?? this.isDefault,
  );
}









