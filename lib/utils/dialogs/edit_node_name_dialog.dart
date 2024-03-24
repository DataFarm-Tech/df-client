import 'dart:async';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/delete_dialog.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:flutter/material.dart';

class EditNodeNameDialog extends StatefulWidget {
  final String nodeId;
  const EditNodeNameDialog({Key? key, required this.nodeId}) : super(key: key);

  @override
  EditNodeNameDialogState createState() => EditNodeNameDialogState();
}

class EditNodeNameDialogState extends State<EditNodeNameDialog> {
  final TextEditingController nodeNameController = TextEditingController();

  Future<String> handleEditNodeName() async {
    try {
      return await DFDataProvider().updateNodeName(
        widget.nodeId,
        nodeNameController.text,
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
      title: const Row(
        children: [Text('Edit Node Name'), Spacer()],
      ),
      content: IntrinsicHeight(
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextFormField(
              controller: nodeNameController,
              validator: (value) {
                if (value != null && value.isEmpty) {
                  return "Please enter a name";
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'New Node Name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final response = await handleEditNodeName();
            if (context.mounted) {
              Navigator.of(context).pop(true);
              ScaffoldMessenger.of(context).showSnackBar(
                mySnackBar(response),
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
