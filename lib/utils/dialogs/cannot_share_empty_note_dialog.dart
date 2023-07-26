import 'package:flutter/material.dart';
import 'package:datafarm_client/utils/dialogs/generic_dialog.dart';

Future<void> showCannotShareEmptyNoteDialog(BuildContext context) {
  return showGenericDialog(
    context: context,
    title: 'Sharing',
    content: 'Empty note cannot be shared',
    optionBuilder: () => {
      'OK': null,
    },
  );
}
