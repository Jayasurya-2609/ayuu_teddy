class EcommerceCategory {
  final String name;
  final String description;

  EcommerceCategory({
    required this.name,
    required this.description,
  });

  factory EcommerceCategory.fromJson(Map<String, dynamic> json) {
    return EcommerceCategory(
      name: json["name"] ?? "",
      description: json["description"] ?? "",
    );
  }
}
