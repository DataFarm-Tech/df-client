import 'package:flutter/material.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';

class EditAccountDialog extends StatefulWidget {
  final String oldFullName;
  final String oldEmail;

  const EditAccountDialog(
      {super.key, required this.oldFullName, required this.oldEmail});

  @override
  State<EditAccountDialog> createState() => _EditAccountDialogState();
}

class _EditAccountDialogState extends State<EditAccountDialog> {
  late TextEditingController userFullName;
  late TextEditingController userEmail;

  @override
  void initState() {
    userFullName = TextEditingController(text: widget.oldFullName);
    userEmail = TextEditingController(text: widget.oldEmail);
    super.initState();
  }

  @override
  void dispose() {
    userFullName.dispose();
    userEmail.dispose();
    super.dispose();
  }

  Future<void> handleUpdateAccount() async {
    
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
                  return "Please enter your new full name";
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your new full name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: userEmail,
              readOnly: true,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 63, 73, 64),
                ),
                hintText: 'Enter your new email',
                disabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 117, 117, 117),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              style: const TextStyle(color: Colors.black),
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
            // TODO: Update the user's name and/or email through API
            print(
                'Updating user name from "${widget.oldFullName}" to "${userFullName.text}"');
            print(
                'Updating user email from "${widget.oldEmail}" to "${userEmail.text}"');
            if (context.mounted) {
              Navigator.of(context).pop(true);
              ScaffoldMessenger.of(context).showSnackBar(
                mySnackBar('Account details updated successfully'),
              );
            }
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}
