import 'package:flutter/material.dart';

class DeliveryButton extends StatelessWidget {
  const DeliveryButton(
      {super.key, required this.onPressed, required this.label, this.width});

  final VoidCallback? onPressed;
  final String label;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: width ?? 0, minHeight: 54),
      child: ElevatedButton(
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
