import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vakinha_app/core/extensions/formatter_extension.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_scaffold.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';
import 'package:vakinha_app/core/ui/widgets/retry_message.dart';
import 'package:vakinha_app/models/order_model.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_controller.dart';
import 'package:vakinha_app/pages/my_orders/my_orders_state.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends BaseState<MyOrdersPage, MyOrdersController> {
  @override
  void onReady() {
    controller.loadOrders();
    super.onReady();
  }

  Future<void> _loginAgain() async {
    showError('Sua sessão expirou, entre novamente');
    final navigator = Navigator.of(context);
    final loggedIn = await navigator.pushNamed('/auth/login');
    if (!mounted) return;
    if (loggedIn == true) {
      controller.loadOrders();
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DeliveryScaffold(
      appBar: DeliveryAppBar(),
      body: BlocConsumer<MyOrdersController, MyOrdersState>(
        listenWhen: (previous, current) =>
            current.status == MyOrdersStatus.unauthorized,
        listener: (context, state) => _loginAgain(),
        builder: (context, state) => ListView(
          padding: MediaQuery.paddingOf(context) + const EdgeInsets.all(16),
          children: [
            Text('Meus pedidos', style: MyTextStyles.textTitle),
            const SizedBox(height: 16),
            ...switch (state.status) {
              MyOrdersStatus.error => [
                  RetryMessage(
                    text: 'Os pedidos não carregaram. Confira sua internet.',
                    onRetry: controller.loadOrders,
                  ),
                ],
              MyOrdersStatus.loaded when state.orders.isEmpty => [
                  Text('Você ainda não fez nenhum pedido.',
                      style: MyTextStyles.textSubtitle),
                ],
              MyOrdersStatus.loaded => [
                  for (final order in state.orders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OrderCard(
                          order: order, productNames: state.productNames),
                    ),
                ],
              _ => [
                  Center(
                    child: Semantics(
                      label: 'Carregando os pedidos',
                      child: LoadingAnimationWidget.threeArchedCircle(
                          color: ColorsApp.price, size: 48),
                    ),
                  ),
                ],
            },
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.productNames});

  final OrderModel order;
  final Map<int, String> productNames;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                'Pedido nº ${order.id}',
                style: MyTextStyles.textBold
                    .copyWith(fontSize: 14, color: ColorsApp.price),
              ),
              if (order.createdAt case final date?)
                Text(DateFormat("dd/MM/yyyy 'às' HH:mm").format(date),
                    style: MyTextStyles.textSubtitle.copyWith(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in order.items)
            Text(
              '${item.amount}x '
              '${productNames[item.productId] ?? 'Lanche fora do cardápio'}',
              style: MyTextStyles.textBold
                  .copyWith(fontSize: 16, color: ColorsApp.text),
            ),
          const SizedBox(height: 8),
          Text('Entrega em ${order.address}',
              style: MyTextStyles.textSubtitle.copyWith(fontSize: 14)),
          if (order.payment case final payment?)
            Text('Pagamento na entrega: ${payment.label}',
                style: MyTextStyles.textSubtitle.copyWith(fontSize: 14)),
          if (order.total case final total?) ...[
            const SizedBox(height: 8),
            Text('Total: ${total.currentcyPTBR}',
                style: MyTextStyles.textBold
                    .copyWith(fontSize: 16, color: ColorsApp.price)),
          ],
        ],
      ),
    );
  }
}
