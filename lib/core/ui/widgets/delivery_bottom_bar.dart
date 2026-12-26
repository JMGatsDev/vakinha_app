import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';

/// Barra de vidro no rodapé, com a ação principal da tela.
class DeliveryBottomBar extends StatelessWidget {
  const DeliveryBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Sobe com o teclado, para a ação continuar visível.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(12),
        child: GlassPanel(
          blur: true,
          padding: const EdgeInsets.all(12),
          child: child,
        ),
      ),
    );
  }
}
