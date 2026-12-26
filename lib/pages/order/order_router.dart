import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/pages/order/order_controller.dart';
import 'package:vakinha_app/pages/order/order_page.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';
import 'package:vakinha_app/repository/order/order_repository_impl.dart';

class OrderRouter {
  OrderRouter._();

  static Widget get page => MultiProvider(
        providers: [
          Provider<OrderRepository>(
            create: (context) => OrderRepositoryImpl(dio: context.read()),
          ),
          Provider(
            create: (context) => OrderController(context.read()),
          ),
        ],
        builder: (context, child) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;
          return OrderPage(bag: args['bag'], onChanged: args['onChanged']);
        },
      );
}
