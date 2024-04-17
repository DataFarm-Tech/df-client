import 'package:flutter/material.dart';
import 'package:datafarm/utils/dialogs/generic_dialog.dart';

Future<bool> showExportDataDialog(BuildContext context,
    {bool dismissibleBool = true}) {
  return showGenericDialog<bool>(
    context: context,
    title: 'Export Node Data',
    content: 'Do you want to recieve an email with the node data?',
    optionBuilder: () => {
      'Export Data': true,
      'No': false,
    },
    dismissibleBool: dismissibleBool,
    // return value if chose, else return default false value
  ).then((value) => value ?? false);
}
