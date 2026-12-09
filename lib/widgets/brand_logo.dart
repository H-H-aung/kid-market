import 'dart:math' as math;

import 'package:flutter/material.dart';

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

  double get _width => markSize != null
      ? markSize! * 3.6
      : large
      ? 260
      : 170;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final availableWidth = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : _width;
      final width = math.min(stacked ? _width * .9 : _width, availableWidth);
      return Semantics(
        label: 'Kids World Education logo',
        image: true,
        child: Image.asset(
          'assets/image.png',
          width: width,
          height: width / 3.88,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      );
    },
  );
}
