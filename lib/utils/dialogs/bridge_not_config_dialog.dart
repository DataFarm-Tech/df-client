import 'package:flutter/material.dart';
import 'package:datafarm/utils/dialogs/generic_dialog.dart';

Future<void> showPasswordResetEmailSentDialog(BuildContext context) {
  return showGenericDialog(
    context: context,
    title: 'Bridge not configured',
    content: 'BridgeId has not been set. Please configure your Bridge ID in Settings',
    optionBuilder: () => {
      'OK': null,
    },
  );
}
