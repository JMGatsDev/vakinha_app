import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vakinha_app/core/extensions/formatter_extension.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_bottom_bar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_button.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_increment_decrement_button.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_scaffold.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';
import 'package:vakinha_app/core/ui/widgets/product_image.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/payment_type.dart';
import 'package:vakinha_app/pages/order/order_controller.dart';
import 'package:vakinha_app/pages/order/order_state.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key, required this.bag, required this.onChanged});

  final List<OrderProductDto> bag;

  /// Avisa o cardápio de cada mudança; quantidade 0 remove o item.
  final ValueChanged<OrderProductDto> onChanged;

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends BaseState<OrderPage, OrderController> {
  late final _bag = [...widget.bag];
  final addressC = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  PaymentType? _payment;

  @override
  void dispose() {
    addressC.dispose();
    super.dispose();
  }

  void _setAmount(int index, int amount) {
    final item =
        OrderProductDto(productModel: _bag[index].productModel, amount: amount);
    widget.onChanged(item);
    setState(() {
      if (amount == 0) {
        _bag.removeAt(index);
      } else {
        _bag[index] = item;
      }
    });
    if (_bag.isEmpty) Navigator.pop(context);
  }

  void _send() {
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isEmpty) {
      controller.saveOrder(_bag, addressC.text.trim(), _payment!);
    } else {
      // O campo com erro pode estar fora da tela, atrás do teclado.
      Scrollable.ensureVisible(invalid.first.context, alignment: 0.4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total =
        _bag.fold<double>(0, (total, item) => total + item.totalPrice);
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
            showError('Não foi possível enviar o pedido, tente de novo');
          },
        );
      },
      child: DeliveryScaffold(
        appBar: DeliveryAppBar(),
        body: Builder(
          builder: (context) => SingleChildScrollView(
            padding: MediaQuery.paddingOf(context) + const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Sacola', style: MyTextStyles.textTitle),
                  const SizedBox(height: 12),
                  GlassPanel(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (final (index, item) in _bag.indexed)
                          _OrderLine(
                            item: item,
                            onAmount: (amount) => _setAmount(index, amount),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Entregar em',
                      style: MyTextStyles.textTitle.copyWith(fontSize: 18)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressC,
                    keyboardType: TextInputType.streetAddress,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.fullStreetAddress],
                    decoration: const InputDecoration(
                      labelText: 'Endereço de entrega',
                      helperText: 'Rua, número, bairro e complemento',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Endereço obrigatório'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  Text('Pagar na entrega',
                      style: MyTextStyles.textTitle.copyWith(fontSize: 18)),
                  const SizedBox(height: 12),
                  _PaymentField(onChanged: (payment) => _payment = payment),
                ],
              ),
            ),
          ),
        ),
        bottomBar: DeliveryBottomBar(
          child: Row(
            children: [
              const SizedBox(width: 4),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total',
                        style:
                            MyTextStyles.textSubtitle.copyWith(fontSize: 13)),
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
                    label: 'Finalizar pedido',
                    onPressed: _send,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentField extends StatelessWidget {
  const _PaymentField({required this.onChanged});

  final ValueChanged<PaymentType?> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<PaymentType>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => value == null ? 'Escolha como pagar' : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (field.errorText case final error?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(error,
                  style: MyTextStyles.textRegular
                      .copyWith(fontSize: 13, color: ColorsApp.dangerText)),
            ),
          GlassPanel(
            child: RadioGroup<PaymentType>(
              groupValue: field.value,
              onChanged: (value) {
                field.didChange(value);
                onChanged(value);
              },
              child: Column(
                children: [
                  for (final payment in PaymentType.values)
                    RadioListTile<PaymentType>(
                      value: payment,
                      activeColor: ColorsApp.price,
                      title: Text(
                        payment.label,
                        style: MyTextStyles.textMedium
                            .copyWith(fontSize: 16, color: ColorsApp.text),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine({required this.item, required this.onAmount});

  final OrderProductDto item;
  final ValueChanged<int> onAmount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ProductImage(
                url: item.productModel.image, width: 56, height: 56),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productModel.name,
                  style: MyTextStyles.textBold
                      .copyWith(fontSize: 16, color: ColorsApp.text),
                ),
                Text(
                  item.totalPrice.currentcyPTBR,
                  style: MyTextStyles.textMedium
                      .copyWith(fontSize: 14, color: ColorsApp.price),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          DeliveryIncrementDecrementButton(
            amout: item.amount,
            removes: item.amount == 1,
            incrementTap: () => onAmount(item.amount + 1),
            decrementTap: () => onAmount(item.amount - 1),
          ),
        ],
      ),
    );
  }
}
