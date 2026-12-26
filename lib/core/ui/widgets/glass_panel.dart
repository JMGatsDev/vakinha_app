import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 24,
    this.blur = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Só para painéis com conteúdo passando por trás: desfocar custa caro, e o
  /// fundo do app já é desfocado.
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: ColorsApp.glassBorder),
        color: blur ? const Color(0x8C1C1310) : null,
        gradient: blur
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0x2EFFFFFF), Color(0x12FFFFFF)],
              ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: blur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: panel)
          : panel,
    );
  }
}
