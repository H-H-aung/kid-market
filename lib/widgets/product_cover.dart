import 'package:flutter/material.dart';
import 'package:kids_mart/models/product.dart';

class ProductCover extends StatelessWidget {
  const ProductCover({super.key, required this.product, this.large = false});
  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final cover = ClipRRect(
      borderRadius: BorderRadius.circular(large ? 24 : 18),
      child: ColoredBox(
        color: product.color,
        child: product.imageUrl?.trim().isNotEmpty == true
            ? Image.network(
                product.imageUrl!,
                width: large ? double.infinity : null,
                fit: large ? BoxFit.contain : BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => _fallback(),
              )
            : _fallback(),
      ),
    );
    return cover;
  }

  Widget _fallback() => Center(child: Icon(product.icon, color: Colors.white, size: large ? 72 : 48));
}
