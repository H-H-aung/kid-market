import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';

class BrandLogo extends StatelessWidget {
  final bool large;
  final bool stacked;
  final double? markSize;
  const BrandLogo({
    super.key,
    this.large = false,
    this.stacked = false,
    this.markSize,
  });

  double get _resolvedMarkSize => markSize ?? (large ? 58 : 42);

  Widget get _mark => Container(
        width: _resolvedMarkSize,
        height: _resolvedMarkSize,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_resolvedMarkSize * .26),
          border: Border.all(color: const Color(0xFFE4ECF4)),
          boxShadow: [
            BoxShadow(
              color: ink.withValues(alpha: .08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Transform.scale(
          scale: 1.5,
          child: Image.asset(
            'assets/Kids_world.logo.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            semanticLabel: 'Kids Mart panda logo',
          ),
        ),
      );

  Widget get _wordmark => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        'Kids',
        style: TextStyle(
          color: blue,
          fontSize: large ? 30 : 21,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        'Mart',
        style: TextStyle(
          color: const Color(0xFFFF9F1C),
          fontSize: large ? 30 : 21,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => stacked
      ? Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _mark,
            SizedBox(height: large ? 10 : 7),
            _wordmark,
          ],
        )
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _mark,
            SizedBox(width: large ? 10 : 8),
            _wordmark,
          ],
        );
}
