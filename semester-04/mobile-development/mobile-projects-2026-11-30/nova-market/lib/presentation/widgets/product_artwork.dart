import 'package:flutter/material.dart';

import '../../domain/models/product_model.dart';

/// Displays product image if [Product.imageUrl] is provided and valid,
/// otherwise renders a crisp Material 3 generative artwork tailored to the category.
class ProductArtwork extends StatelessWidget {
  const ProductArtwork({
    super.key,
    required this.product,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.iconSize = 52,
    this.showBrandBadge = true,
  });

  final Product product;
  final BorderRadius borderRadius;
  final double iconSize;
  final bool showBrandBadge;

  @override
  Widget build(BuildContext context) {
    final hasUrl =
        product.imageUrl != null && product.imageUrl!.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: borderRadius,
      child: hasUrl
          ? Image.network(
              product.imageUrl!.trim(),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => _GenerativeArtwork(
                product: product,
                iconSize: iconSize,
                showBrandBadge: showBrandBadge,
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return _GenerativeArtwork(
                  product: product,
                  iconSize: iconSize,
                  showBrandBadge: showBrandBadge,
                );
              },
            )
          : _GenerativeArtwork(
              product: product,
              iconSize: iconSize,
              showBrandBadge: showBrandBadge,
            ),
    );
  }
}

class _GenerativeArtwork extends StatelessWidget {
  const _GenerativeArtwork({
    required this.product,
    required this.iconSize,
    required this.showBrandBadge,
  });

  final Product product;
  final double iconSize;
  final bool showBrandBadge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = product.category.accentColor;
    final secondary = product.category.secondaryColor;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  primary.withValues(alpha: 0.42),
                  secondary.withValues(alpha: 0.22),
                ]
              : [
                  primary.withValues(alpha: 0.16),
                  secondary.withValues(alpha: 0.24),
                ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: isDark ? 0.22 : 0.14),
              ),
            ),
          ),
          Positioned(
            left: -18,
            bottom: -18,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: secondary.withValues(alpha: isDark ? 0.20 : 0.18),
              ),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.85),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(product.displayIcon, size: iconSize, color: primary),
            ),
          ),
          if (showBrandBadge)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  product.brand,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
