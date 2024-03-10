import 'package:flutter/material.dart';
import 'package:datafarm/utils/dialogs/generic_dialog.dart';

Future<bool> showDeleteDeviceDialog(BuildContext context) {
  return showGenericDialog<bool>(
    context: context,
    title: 'Delete Device',
    content: 'Are you sure you want to delete this item?',
    optionBuilder: () => {
      'Cancel': false,
      'Delete': true,
    },
    // return value if chose, else return default false value
  ).then((value) => value ?? false);
}

Future<bool> showDeletePaddockDialog(BuildContext context) {
  return showGenericDialog<bool>(
    context: context,
    title: 'Delete Paddock',
    content: 'Are you sure you want to delete selected paddock?',
    optionBuilder: () => {
      'Cancel': false,
      'Delete': true,
    },
    // return value if chose, else return default false value
  ).then((value) => value ?? false);
}
