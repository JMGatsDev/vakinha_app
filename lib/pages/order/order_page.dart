import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vakinha_app/core/extensions/formatter_extension.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/helpers/size_extensions.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_button.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/pages/order/order_controller.dart';
import 'package:vakinha_app/pages/order/order_state.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key, required this.bag});

  final List<OrderProductDto> bag;

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends BaseState<OrderPage, OrderController> {
  final addressC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    addressC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total =
        widget.bag.fold<double>(0, (total, item) => total + item.totalPrice);
    return BlocListener<OrderController, OrderState>(
      listener: (context, state) {
        state.status.matchAny(
          any: hideLoader,
          sending: showLoader,
          success: () {
            hideLoader();
            showSuccess('Pedido enviado com sucesso');
            Navigator.pop(context, true);
          },
          unauthorized: () {
            hideLoader();
            showError('Sua sessão expirou, entre novamente');
            Navigator.pushNamed(context, '/auth/login');
          },
          error: () {
            hideLoader();
            showError('Erro ao enviar o pedido');
          },
        );
      },
      child: Scaffold(
        appBar: DeliveryAppBar(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Seu pedido', style: MyTextStyles.textTitle),
                const SizedBox(height: 10),
                for (final item in widget.bag)
                  _OrderLine(
                    label: '${item.amount}x ${item.productModel.name}',
                    value: item.totalPrice,
                    style: MyTextStyles.textRegular,
                  ),
                const Divider(),
                _OrderLine(
                  label: 'Total',
                  value: total,
                  style: MyTextStyles.textExtraBold,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: addressC,
                  decoration: const InputDecoration(
                    labelText: 'Endereço de entrega',
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Endereço obrigatório'
                      : null,
                ),
                const SizedBox(height: 20),
                DeliveryButton(
                  width: context.screenWidth,
                  label: 'Finalizar pedido',
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      controller.saveOrder(widget.bag, addressC.text.trim());
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine(
      {required this.label, required this.value, required this.style});

  final String label;
  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style.copyWith(fontSize: 16))),
          Text(value.currentcyPTBR, style: style.copyWith(fontSize: 16)),
        ],
      ),
    );
  }
}
