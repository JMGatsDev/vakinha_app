import 'package:flutter/material.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';

mixin Messages<T extends StatefulWidget> on State<T> {
  void showError(String message) =>
      _show(message, ColorsApp.danger, Icons.error_outline);

  void showInfo(String message) =>
      _show(message, ColorsApp.surface, Icons.info_outline);

  void showSuccess(String message) =>
      _show(message, ColorsApp.primary, Icons.check_circle_outline);

  void _show(String message, Color color, IconData icon) {
    showTopSnackBar(
      Overlay.of(context),
      Semantics(
        liveRegion: true,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(AppStyles.radius),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: MyTextStyles.textBold
                        .copyWith(fontSize: 15, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
