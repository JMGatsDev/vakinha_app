import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.width, this.height});

  final String url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: ColorsApp.surface,
      child: const Icon(Icons.lunch_dining, color: ColorsApp.textMuted),
    );
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null ? placeholder : child,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
