import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';

class DeliveryIncrementDecrementButton extends StatelessWidget {
  final int amout;
  final VoidCallback incrementTap;

  /// Nulo quando a quantidade já é a mínima.
  final VoidCallback? decrementTap;

  /// Diminuir tira o item da sacola.
  final bool removes;

  const DeliveryIncrementDecrementButton(
      {super.key,
      required this.amout,
      required this.incrementTap,
      required this.decrementTap,
      this.removes = false});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: ColorsApp.glassBorder),
        borderRadius: BorderRadius.circular(AppStyles.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: removes ? 'Remover' : 'Diminuir',
            onPressed: decrementTap,
            color: ColorsApp.text,
            icon: Icon(removes ? Icons.delete_outline : Icons.remove),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              amout.toString(),
              textAlign: TextAlign.center,
              style: MyTextStyles.textExtraBold
                  .copyWith(fontSize: 18, color: ColorsApp.text),
            ),
          ),
          IconButton(
            tooltip: 'Aumentar',
            onPressed: incrementTap,
            color: ColorsApp.text,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
