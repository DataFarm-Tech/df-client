import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:flutter/material.dart';

class EditDisplayNameDialog extends StatefulWidget {
  const EditDisplayNameDialog({super.key});

  @override
  State<EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<EditDisplayNameDialog> {
  final TextEditingController serialNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Display Name'),
      content: IntrinsicHeight(
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextFormField(
              controller: serialNumberController,
              validator: (value) {
                if (value != null && value.isEmpty) {
                  return "Please enter your name";
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await AppSettings().setBridgeId(serialNumberController.text);
            if (context.mounted) {
              Navigator.of(context).pop(true);
              ScaffoldMessenger.of(context).showSnackBar(
                mySnackBar('Display name updated successfully'),
              );
            }
          },
          child: const Text('Update'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
