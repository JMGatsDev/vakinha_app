import 'dart:ui';

import 'package:flutter/material.dart';

class DeliveryAppBar extends AppBar {
  DeliveryAppBar({super.key, super.actions})
      : super(
          title: Image.asset(
            'assets/images/logo.png',
            width: 92,
            semanticLabel: 'Vakinha Burger',
          ),
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: const ColoredBox(
                color: Color(0x8C140E0E),
                child: SizedBox.expand(),
              ),
            ),
          ),
        );
}
