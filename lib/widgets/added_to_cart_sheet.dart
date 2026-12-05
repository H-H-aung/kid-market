import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/models/product.dart';
import 'package:kids_mart/widgets/product_cover.dart';

Future<void> showAddedToCartSheet(BuildContext context, {required Product product, int quantity = 1, VoidCallback? onViewCart}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  backgroundColor: Colors.transparent,
  builder: (sheetContext) => Container(
    padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.paddingOf(sheetContext).bottom),
    decoration: const BoxDecoration(color: canvas, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Row(children: [Icon(Icons.check_circle_rounded, color: Color(0xFF159B72)), SizedBox(width: 8), Text('Added to cart', style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900))]),
      const SizedBox(height: 18),
      Row(children: [SizedBox(width: 64, height: 64, child: ProductCover(product: product)), const SizedBox(width: 12), Expanded(child: Text('$quantity × ${product.title}', style: const TextStyle(color: ink, fontWeight: FontWeight.w800)))]),
      const SizedBox(height: 20),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: onViewCart == null ? null : () { Navigator.pop(sheetContext); WidgetsBinding.instance.addPostFrameCallback((_) => onViewCart()); }, child: const Text('View cart'))),
      TextButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('Keep shopping')),
    ]),
  ),
);
