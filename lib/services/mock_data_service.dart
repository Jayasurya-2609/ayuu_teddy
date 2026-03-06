import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/banner_model.dart';
import '../models/category.dart';
import '../models/product.dart';

class MockDataService {
  MockDataService._();

  static final MockDataService instance = MockDataService._();

  List<Product>? _products;
  List<CategoryModel>? _categories;
  List<BannerModel>? _banners;

  Future<void> warmUp() async {
    await Future.wait([
      _loadProducts(),
      _loadCategories(),
      _loadBanners(),
    ]);
  }

  Future<List<Product>> getProducts() async {
    await _loadProducts();
    return _products!;
  }

  Future<List<Product>> getFeaturedProducts() async {
    final products = await getProducts();
    return products.where((p) => p.tags.contains('featured')).toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    await _loadCategories();
    return _categories!;
  }

  Future<List<BannerModel>> getBanners() async {
    await _loadBanners();
    return _banners!;
  }

  Future<void> _loadProducts() async {
    if (_products != null) return;
    final raw = await rootBundle.loadString('assets/data/products.json');
    final data = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    _products = data.map(Product.fromJson).toList();
  }

  Future<void> _loadCategories() async {
    if (_categories != null) return;
    final raw = await rootBundle.loadString('assets/data/categories.json');
    final data = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    _categories = data.map(CategoryModel.fromJson).toList();
  }

  Future<void> _loadBanners() async {
    if (_banners != null) return;
    final raw = await rootBundle.loadString('assets/data/banners.json');
    final data = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    _banners = data.map(BannerModel.fromJson).toList();
  }
}











