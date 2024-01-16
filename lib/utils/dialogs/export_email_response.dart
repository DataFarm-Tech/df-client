import 'package:flutter/material.dart';
import 'package:datafarm/utils/dialogs/generic_dialog.dart';

Future<void> showExportEmailResponseDialog(
    BuildContext context, String response) {
  return showGenericDialog(
    context: context,
    title: '',
    content: response,
    optionBuilder: () => {
      'OK': null,
    },
  );
}
