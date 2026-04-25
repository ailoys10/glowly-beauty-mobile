// lib/utils/snackbar_helper.dart
import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class SnackBarHelper {
  static void showSuccess(BuildContext context, String message) => _show(
      context, message, AppTheme.successColor, Icons.check_circle_rounded);

  static void showError(BuildContext context, String message) =>
      _show(context, message, AppTheme.errorColor, Icons.error_rounded);

  static void showInfo(BuildContext context, String message) =>
      _show(context, message, AppTheme.primaryColor, Icons.info_rounded);

  static void _show(
      BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(
            child: Text(message,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w500))),
      ]),
      backgroundColor: color,
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }
}
