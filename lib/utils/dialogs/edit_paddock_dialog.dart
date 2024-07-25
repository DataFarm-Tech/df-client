import 'dart:async';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/delete_dialog.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:flutter/material.dart';

class EditPaddockDialog extends StatefulWidget {
  final String paddockId;
  const EditPaddockDialog({Key? key, required this.paddockId})
      : super(key: key);

  @override
  EditPaddockDialogState createState() => EditPaddockDialogState();
}

class EditPaddockDialogState extends State<EditPaddockDialog> {
  final TextEditingController paddockNameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Add form key

  Future<String> handleEditPaddock() async {
    try {
      return await DFDataProvider().updatePaddock(
        widget.paddockId,
        paddockNameController.text,
      );
    } on TimeoutException catch (_) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  Future<String> handleDeletePaddock() async {
    try {
      return await DFDataProvider().deletePaddock(
        widget.paddockId,
      );
    } on TimeoutException catch (_) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Text('Edit Paddock'),
          const Spacer(),
          IconButton(
            onPressed: () async {
              final shouldDelete = await showDeletePaddockDialog(context);
              if (shouldDelete) {
                final response = await handleDeletePaddock();
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    mySnackBar(response),
                  );
                }
              }
            },
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      content: Form(
        // Wrap with Form widget
        key: _formKey, // Assign the key
        child: IntrinsicHeight(
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextFormField(
                controller: paddockNameController,
                validator: (value) {
                  if (value != null && value.isEmpty) {
                    return "Please enter a name";
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'New Paddock Name',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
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
            if (_formKey.currentState!.validate()) {
              // Validate form
              final response = await handleEditPaddock();
              if (context.mounted) {
                Navigator.of(context).pop(true);
                ScaffoldMessenger.of(context).showSnackBar(
                  mySnackBar(response),
                );
              }
            }
          },
          child: const Text('Update'),
        ),
      ],
    );
  }
}
