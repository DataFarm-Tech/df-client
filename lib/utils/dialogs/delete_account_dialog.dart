import 'package:flutter/material.dart';
import 'package:datafarm/utils/dialogs/generic_dialog.dart';

Future<bool> showDeleteAccountDialog(BuildContext context) {
  return showGenericDialog<bool>(
    context: context,
    title: 'Delete Account',
    content:
        'Are you sure you want to delete you account? This action is irreversible and all data will be lost.',
    optionBuilder: () => {
      'Cancel': false,
      'Delete': true,
    },
    // return value if chose, else return default false value
  ).then((value) => value ?? false);
}
