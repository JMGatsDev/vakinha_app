import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

mixin Loader<T extends StatefulWidget> on State<T> {
  var isOpen = false;

  void showLoader() {
    if (!isOpen) {
      isOpen = true;
      showDialog(
        context: context,
        // Se o usuário fechasse o loader, o hideLoader fecharia a tela.
        barrierDismissible: false,
        builder: (context) {
          return PopScope(
            canPop: false,
            child: LoadingAnimationWidget.threeArchedCircle(
                color: Colors.white, size: 60),
          );
        },
      );
    }
  }

  void hideLoader() {
    if (isOpen) {
      isOpen = false;
      Navigator.of(context).pop();
    }
  }
}
