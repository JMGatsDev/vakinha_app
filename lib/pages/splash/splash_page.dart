import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/ui/helpers/size_extensions.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_button.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _showButton = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    const storage = FlutterSecureStorage();
    final isLoggedIn = await storage.containsKey(key: 'accessToken');
    if (!mounted) return;
    if (isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      setState(() => _showButton = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ColorsApp.dark,
        body: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/lanche.png',
                width: context.screenWidth,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.35),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/logo.png',
                      semanticLabel: 'Vakinha Burger'),
                  const SizedBox(height: 28),
                  // Quem já entrou segue direto, sem ver o botão piscar.
                  AnimatedOpacity(
                    opacity: _showButton ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: DeliveryButton(
                      width: context.percentWidth(0.6),
                      onPressed: _showButton
                          ? () => Navigator.of(context)
                              .pushReplacementNamed('/home')
                          : null,
                      label: 'Ver cardápio',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
