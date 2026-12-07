import 'package:flutter/material.dart';

class Product {
  final String id;
  final String categoryId;
  final String title;
  final String age;
  final double price;
  final IconData icon;
  final Color color;
  final String description;
  final String? imageUrl;
  final List<String> imageUrls;

  const Product(
    this.title,
    this.age,
    this.price,
    this.icon,
    this.color, {
    String? id,
    this.categoryId = '',
    this.description = '',
    this.imageUrl,
    this.imageUrls = const [],
  }) : id = id ?? title;

  List<String> get images {
    final all = <String>[
      ...imageUrls.where((url) => url.trim().isNotEmpty),
      if (imageUrl?.trim().isNotEmpty == true) imageUrl!,
    ];
    return all.toSet().toList(growable: false);
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'] ?? json['sale_price'] ?? 0;
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice.toString()) ?? 0;
    return Product(
      (json['title'] ?? json['name'] ?? 'Untitled product').toString(),
      (json['age'] ?? json['age_group'] ?? '').toString(),
      price,
      Icons.menu_book_rounded,
      const Color(0xFFDCEEFF),
      id: (json['id'] ?? json['product_id'] ?? json['slug'] ?? '').toString(),
      categoryId: (json['category_id'] ?? json['category'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      imageUrl: json['image_url']?.toString(),
      imageUrls: (json['image_urls'] is List)
          ? (json['image_urls'] as List)
                .map((value) => value.toString())
                .toList(growable: false)
          : const [],
    );
  }
}
