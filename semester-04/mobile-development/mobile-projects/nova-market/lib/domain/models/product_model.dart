import 'package:flutter/material.dart';

enum ProductCategory {
  electronics(
    label: 'Электроника',
    icon: Icons.devices_other_rounded,
    accentColor: Color(0xFF4F46E5),
    secondaryColor: Color(0xFF06B6D4),
  ),
  audio(
    label: 'Аудио',
    icon: Icons.headphones_rounded,
    accentColor: Color(0xFF7C3AED),
    secondaryColor: Color(0xFFEC4899),
  ),
  clothing(
    label: 'Одежда',
    icon: Icons.checkroom_rounded,
    accentColor: Color(0xFF0D9488),
    secondaryColor: Color(0xFF34D399),
  ),
  home(
    label: 'Дом и уют',
    icon: Icons.chair_rounded,
    accentColor: Color(0xFFD97706),
    secondaryColor: Color(0xFFFBBF24),
  ),
  sport(
    label: 'Спорт',
    icon: Icons.fitness_center_rounded,
    accentColor: Color(0xFFE11D48),
    secondaryColor: Color(0xFFFB7185),
  ),
  books(
    label: 'Книги',
    icon: Icons.menu_book_rounded,
    accentColor: Color(0xFF2563EB),
    secondaryColor: Color(0xFF60A5FA),
  );

  const ProductCategory({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.secondaryColor,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final Color secondaryColor;
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.category,
    required this.stock,
    this.rating = 4.8,
    this.reviewsCount = 24,
    this.iconOverride,
    this.imageUrl,
    this.isFeatured = false,
    this.specs = const {},
  });

  final String id;
  final String title;
  final String brand;
  final String description;
  final double price;
  final double? oldPrice;
  final ProductCategory category;
  final int stock;
  final double rating;
  final int reviewsCount;
  final IconData? iconOverride;
  final String? imageUrl;
  final bool isFeatured;
  final Map<String, String> specs;

  bool get inStock => stock > 0;
  bool get isLowStock => stock > 0 && stock <= 3;

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  IconData get displayIcon => iconOverride ?? category.icon;

  Product copyWith({
    String? id,
    String? title,
    String? brand,
    String? description,
    double? price,
    double? oldPrice,
    bool clearOldPrice = false,
    ProductCategory? category,
    int? stock,
    double? rating,
    int? reviewsCount,
    IconData? iconOverride,
    String? imageUrl,
    bool? isFeatured,
    Map<String, String>? specs,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      oldPrice: clearOldPrice ? null : (oldPrice ?? this.oldPrice),
      category: category ?? this.category,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      iconOverride: iconOverride ?? this.iconOverride,
      imageUrl: imageUrl ?? this.imageUrl,
      isFeatured: isFeatured ?? this.isFeatured,
      specs: specs ?? this.specs,
    );
  }
}
