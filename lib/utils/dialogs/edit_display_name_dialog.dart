import 'dart:async';
import 'package:flutter/material.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';

class EditDisplayNameDialog extends StatefulWidget {
  const EditDisplayNameDialog({super.key});

  @override
  State<EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<EditDisplayNameDialog> {
  late TextEditingController userFullName = TextEditingController();
  late String userEmail;

  @override
  void initState() {
    userEmail = FirebaseAuthProvider().currentUser!.email;
    _initialiseUserFullName();
    super.initState();
  }

  @override
  void dispose() {
    userFullName.dispose();
    super.dispose();
  }

  // Fetch the user's full name and set it in the text field
  Future<void> _initialiseUserFullName() async {
    final name = await DFDataProvider().getUserDisplayName(userEmail);
    userFullName.text = name;
  }

  Future<String?> handleUpdateAccount() async {
    try {
      // Split full name into first and last names
      final fullName = userFullName.text.split(' ');
      final newFirstName = fullName.first;
      // If full name has more than one word, join the rest to form last name
      final newLastName =
          fullName.length > 1 ? fullName.sublist(1).join(' ') : '';

      final response = await DFDataProvider().updateUserFullName(
        userEmail,
        newFirstName, 
        newLastName,
      );

      // Return the new display name instead of "Success"
      return response == 'Success' ? userFullName.text : null;
    } on TimeoutException catch (_) {
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Display Name'),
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
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, null);
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            final newName = await handleUpdateAccount();
            if (newName != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                mySnackBar('Display name updated successfully'),
              );
              Navigator.pop(context, newName);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                mySnackBar('Failed to update display name'),
              );
            }
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}
