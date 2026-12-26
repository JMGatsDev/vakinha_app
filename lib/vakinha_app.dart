import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:vakinha_app/core/provider/application_bindings.dart';
import 'package:vakinha_app/core/ui/styles/app_theme.dart';
import 'package:vakinha_app/pages/auth/cadastro/register_router.dart';
import 'package:vakinha_app/pages/auth/login/login_router.dart';
import 'package:vakinha_app/pages/home/home_router.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_router.dart';
import 'package:vakinha_app/pages/order/order_router.dart';
import 'package:vakinha_app/pages/product_datail/product_datail_router.dart';
import 'package:vakinha_app/pages/splash/splash_page.dart';

class VakinhaApp extends StatelessWidget {
  const VakinhaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ApplicationBindings(
      child: MaterialApp(
        title: 'Vakinha Burger',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.themeData,
        routes: {
          '/': (context) => const SplashPage(),
          '/home': (context) => HomeRouter.page,
          '/home/productDetail': (context) => ProductDetailRouter.page,
          '/order': (context) => OrderRouter.page,
          '/orders': (context) => MyOrdersRouter.page,
          '/auth/login': (context) => LoginRouter.page,
          '/auth/register': (context) => RegisterRouter.page
        },
      ),
    );
  }
}
