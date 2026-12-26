import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_controller.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_page.dart';
import 'package:vakinha_app/repository/order/order_repository.dart';
import 'package:vakinha_app/repository/order/order_repository_impl.dart';
import 'package:vakinha_app/repository/products/products_repository.dart';
import 'package:vakinha_app/repository/products/products_repository_impl.dart';

class MyOrdersRouter {
  MyOrdersRouter._();

  static Widget get page => MultiProvider(
        providers: [
          Provider<OrderRepository>(
            create: (context) => OrderRepositoryImpl(dio: context.read()),
          ),
          Provider<ProductsRepository>(
            create: (context) => ProductsRepositoryImpl(context.read()),
          ),
          Provider(
            create: (context) =>
                MyOrdersController(context.read(), context.read()),
          ),
        ],
        child: const MyOrdersPage(),
      );
}
