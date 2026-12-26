import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/core/extensions/formatter_extension.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_bottom_bar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_button.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/pages/home/home_controller.dart';

class ShoppinBagWidget extends StatelessWidget {
  const ShoppinBagWidget({super.key, required this.bag});

  final List<OrderProductDto> bag;

  @override
  Widget build(BuildContext context) {
    final total = bag.fold<double>(0, (total, item) => total + item.totalPrice);
    final amount = bag.fold<int>(0, (total, item) => total + item.amount);
    return DeliveryBottomBar(
      child: Row(
        children: [
          const SizedBox(width: 4),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(amount == 1 ? '1 item' : '$amount itens',
                    style: MyTextStyles.textSubtitle.copyWith(fontSize: 13)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    total.currentcyPTBR,
                    style: MyTextStyles.textExtraBold
                        .copyWith(fontSize: 18, color: ColorsApp.text),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
              flex: 3,
              child: DeliveryButton(
                  onPressed: () => _goORder(context), label: 'Ver sacola')),
        ],
      ),
    );
  }

  Future<void> _goORder(BuildContext context) async {
    final navigator = Navigator.of(context);
    final controller = context.read<HomeController>();
    const storage = FlutterSecureStorage();
    if (!await storage.containsKey(key: 'accessToken')) {
      //login
      final loggedIn = await navigator.pushNamed('/auth/login');
      await controller.checkSession();
      if (loggedIn != true) return;
    }
    //order
    final ordered = await navigator.pushNamed('/order', arguments: {
      'bag': bag,
      'onChanged': controller.addOrRemoveUpdateBag,
    });
    if (ordered == true) {
      controller.clearBag();
    }
    await controller.checkSession();
  }
}
