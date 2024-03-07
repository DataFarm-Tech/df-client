import 'package:flutter/material.dart';
import 'package:datafarm/utils/dialogs/generic_dialog.dart';

Future<void> showTimeoutDialog(BuildContext context) {
  return showGenericDialog(
    context: context,
    title: 'Request Timeout',
    content: 'Please check your internet connection and try again.',
    optionBuilder: () => {
      'OK': null,
    },
  );
}
