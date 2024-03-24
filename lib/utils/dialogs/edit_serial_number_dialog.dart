import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:flutter/material.dart';

class EditSerialNumberDialog extends StatefulWidget {
  const EditSerialNumberDialog({super.key});

  @override
  State<EditSerialNumberDialog> createState() => _EditSerialNumberDialogState();
}

class _EditSerialNumberDialogState extends State<EditSerialNumberDialog> {
  final TextEditingController serialNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Bridge Setup'),
      content: IntrinsicHeight(
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextFormField(
              controller: serialNumberController,
              validator: (value) {
                if (value != null && value.isEmpty) {
                  return "Please enter a name";
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Serial Number',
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
                mySnackBar('Bridge serial number updated successfully'),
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
