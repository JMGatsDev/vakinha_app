import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vakinha_app/core/extensions/formatter_extension.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/helpers/size_extensions.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_bottom_bar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_increment_decrement_button.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_scaffold.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';
import 'package:vakinha_app/core/ui/widgets/product_image.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/product_datail/product_detail_controller.dart';

class ProductDatailPage extends StatefulWidget {
  final ProductModel productModel;
  final OrderProductDto? orderProductDto;

  const ProductDatailPage(
      {super.key, required this.productModel, this.orderProductDto});

  @override
  State<ProductDatailPage> createState() => _ProductDatailPageState();
}

class _ProductDatailPageState
    extends BaseState<ProductDatailPage, ProductDetailController> {
  @override
  void initState() {
    final amount = widget.orderProductDto?.amount ?? 1;
    context
        .read<ProductDetailController>()
        .initial(amount, widget.orderProductDto != null);
    super.initState();
  }

  void _close(int amount) => Navigator.of(context).pop(
        OrderProductDto(productModel: widget.productModel, amount: amount),
      );

  void _showConfirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover da sacola?'),
        content: Text('${widget.productModel.name} vai sair do seu pedido.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ColorsApp.dangerText),
            onPressed: () {
              Navigator.of(context).pop();
              _close(0);
            },
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.productModel;
    final inBag = widget.orderProductDto != null;
    final imageHeight = context.percentHeight(0.5);
    return DeliveryScaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(4),
          child: BackButton(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(Color(0x99140E0E)),
            ),
          ),
        ),
      ),
      body: Builder(
        builder: (context) => SingleChildScrollView(
          child: Stack(
            children: [
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black, Colors.transparent],
                  stops: [0.75, 1],
                ).createShader(bounds),
                child: Hero(
                  tag: product.id,
                  child: ProductImage(
                    url: product.image,
                    width: context.screenWidth,
                    height: imageHeight,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(12, imageHeight - 72, 12,
                    MediaQuery.paddingOf(context).bottom + 12),
                child: GlassPanel(
                  blur: true,
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: MyTextStyles.textTitle),
                        const SizedBox(height: 8),
                        Text(
                          product.description,
                          style:
                              MyTextStyles.textSubtitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          product.price.currentcyPTBR,
                          style: MyTextStyles.textExtraBold
                              .copyWith(fontSize: 20, color: ColorsApp.price),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomBar: DeliveryBottomBar(
        child: BlocBuilder<ProductDetailController, int>(
          builder: (context, amount) => Row(
            children: [
              DeliveryIncrementDecrementButton(
                amout: amount,
                incrementTap: controller.increment,
                decrementTap:
                    amount > (inBag ? 0 : 1) ? controller.decrement : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 54),
                    backgroundColor: amount == 0 ? ColorsApp.danger : null,
                  ),
                  onPressed: () =>
                      amount == 0 ? _showConfirmDelete() : _close(amount),
                  child: AutoSizeText(
                    amount == 0
                        ? 'Remover da sacola'
                        : '${inBag ? 'Atualizar' : 'Adicionar'}  '
                            '${(product.price * amount).currentcyPTBR}',
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
