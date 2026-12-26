import 'package:flutter/material.dart';

class DeliveryPasswordField extends StatefulWidget {
  const DeliveryPasswordField({
    super.key,
    required this.label,
    required this.validator,
    this.controller,
    this.autofillHints,
    this.onSubmitted,
  });

  final String label;
  final FormFieldValidator<String> validator;
  final TextEditingController? controller;
  final Iterable<String>? autofillHints;

  /// Sem ele, o teclado leva ao próximo campo.
  final VoidCallback? onSubmitted;

  @override
  State<DeliveryPasswordField> createState() => _DeliveryPasswordFieldState();
}

class _DeliveryPasswordFieldState extends State<DeliveryPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final onSubmitted = widget.onSubmitted;
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      autofillHints: widget.autofillHints,
      textInputAction:
          onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _obscure ? 'Mostrar senha' : 'Ocultar senha',
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined),
        ),
      ),
      validator: widget.validator,
    );
  }
}
