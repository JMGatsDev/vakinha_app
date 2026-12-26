import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';

/// Página com o fundo do app; o conteúdo passa por trás das barras de vidro.
/// Dentro de [body], `MediaQuery.paddingOf` traz a altura das duas barras.
class DeliveryScaffold extends StatelessWidget {
  const DeliveryScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.bottomBar,
  });

  final PreferredSizeWidget appBar;
  final Widget body;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: ColorsApp.dark,
        image: DecorationImage(
          image: AssetImage('assets/images/fundo.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomBar,
      ),
    );
  }
}
