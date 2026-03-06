class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.category,
    required this.brand,
    required this.sizes,
    required this.images,
    required this.tags,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final double rating;
  final int reviews;
  final String category;
  final String brand;
  final List<String> sizes;
  final List<String> images;
  final List<String> tags;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        price: (json['price'] as num).toDouble(),
        rating: (json['rating'] as num).toDouble(),
        reviews: (json['reviews'] as num).toInt(),
        category: json['category'] as String,
        brand: json['brand'] as String,
        sizes: (json['sizes'] as List<dynamic>).cast<String>(),
        images: (json['images'] as List<dynamic>).cast<String>(),
        tags: (json['tags'] as List<dynamic>).cast<String>(),
      );
}







