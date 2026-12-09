import 'package:flutter/material.dart';

/// Reusable [SnackBar] helper that replaces any snackbar already showing.
class AppSnackBar {
  AppSnackBar._();

  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
