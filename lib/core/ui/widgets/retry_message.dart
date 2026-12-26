import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_button.dart';

class RetryMessage extends StatelessWidget {
  const RetryMessage({super.key, required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(text,
            textAlign: TextAlign.center, style: MyTextStyles.textSubtitle),
        const SizedBox(height: 16),
        DeliveryButton(onPressed: onRetry, label: 'Tentar de novo'),
      ],
    );
  }
}
