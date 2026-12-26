import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vakinha_app/core/extensions/formatter_extension.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';
import 'package:vakinha_app/core/ui/widgets/product_image.dart';
import 'package:vakinha_app/dto/order_product_dto.dart';
import 'package:vakinha_app/models/product_model.dart';
import 'package:vakinha_app/pages/home/home_controller.dart';

class DeliveryProductTile extends StatelessWidget {
  const DeliveryProductTile(
      {super.key, required this.productModel, this.orderProductDto});

  final ProductModel productModel;
  final OrderProductDto? orderProductDto;

  Future<void> _openDetail(BuildContext context) async {
    final controller = context.read<HomeController>();
    final orderProduct = await Navigator.of(context).pushNamed(
      '/home/productDetail',
      arguments: {
        'product': productModel,
        'order': orderProductDto,
      },
    );
    if (orderProduct != null) {
      controller.addOrRemoveUpdateBag(orderProduct as OrderProductDto);
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = orderProductDto?.amount ?? 0;
    return GlassPanel(
      radius: 20,
      child: InkWell(
        onTap: () => _openDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productModel.name,
                      style: MyTextStyles.textBold
                          .copyWith(fontSize: 17, color: ColorsApp.text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      productModel.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: MyTextStyles.textSubtitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      productModel.price.currentcyPTBR,
                      style: MyTextStyles.textBold
                          .copyWith(fontSize: 16, color: ColorsApp.price),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Stack(
                children: [
                  Hero(
                    tag: productModel.id,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: ProductImage(
                          url: productModel.image, width: 112, height: 112),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton(
                      tooltip: 'Adicionar ${productModel.name}'
                          '${amount > 0 ? ', $amount na sacola' : ''}',
                      onPressed: () =>
                          context.read<HomeController>().addOrRemoveUpdateBag(
                                OrderProductDto(
                                    productModel: productModel,
                                    amount: amount + 1),
                              ),
                      icon: Container(
                        constraints:
                            const BoxConstraints(minWidth: 34, minHeight: 34),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ColorsApp.primary,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: ColorsApp.glassBorder),
                        ),
                        child: amount == 0
                            ? const Icon(Icons.add,
                                size: 20, color: Colors.white)
                            : // O rótulo do botão já diz a quantidade.
                            ExcludeSemantics(
                                child: Text('$amount',
                                    style: MyTextStyles.textBold.copyWith(
                                        fontSize: 15, color: Colors.white))),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
