import 'package:flutter/material.dart';

extension SnackBarContext on BuildContext {
  /// Replaces any visible snackbar so messages never queue up.
  void showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }
}
