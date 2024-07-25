import 'package:flutter/material.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';

class EditAccountDialog extends StatefulWidget {
  final String oldFullName;
  final String oldEmail;
  
  const EditAccountDialog({super.key, required this.oldFullName, required this.oldEmail});
  
  @override
  State<EditAccountDialog> createState() => _EditAccountDialogState();
}

class _EditAccountDialogState extends State<EditAccountDialog> {
  late TextEditingController userFullName;

  @override
  void initState() {
    userFullName = TextEditingController(text: widget.oldFullName);
    super.initState();
  }

  @override
  void dispose() {
    userFullName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Account Details'),
      content: IntrinsicHeight(
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextFormField(
              controller: userFullName,
              validator: (value) {
                if (value != null && value.isEmpty) {
                  return "Please enter your name";
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            // TODO: Update the user's name through API
            print('Updating user name from "${widget.oldFullName}" to "${userFullName.text}"');
            if (context.mounted) {
              Navigator.of(context).pop(true);
              ScaffoldMessenger.of(context).showSnackBar(
                mySnackBar('Account name updated successfully'),
              );
            }
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}
