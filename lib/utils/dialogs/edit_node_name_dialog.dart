import 'dart:async';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:flutter/material.dart';

class EditNodeNameDialog extends StatefulWidget {
  final String nodeId;
  final List<Node> nodes;
  const EditNodeNameDialog(
      {Key? key, required this.nodeId, required this.nodes})
      : super(key: key);

  @override
  EditNodeNameDialogState createState() => EditNodeNameDialogState();
}

class EditNodeNameDialogState extends State<EditNodeNameDialog> {
  //form keys
  final _updateNameFormkey = GlobalKey<FormState>();
  final TextEditingController nodeNameController = TextEditingController();

  // used tp show error message after response when duplicate node name is entered
  bool showError = false;

  //to indicate if the name change request is loading
  bool isLoading = false;

  Future<String> handleEditNodeName() async {
    if (_updateNameFormkey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });
      try {
        return await DFDataProvider()
            .updateNodeName(
          widget.nodeId,
          nodeNameController.text,
        )
            .then((response) {
          setState(() {
            isLoading = false;
          });
          return response;
        });
      } on TimeoutException catch (_) {
        return "Request timed out";
      } catch (e) {
        return "Error occurred: $e";
      }
    } else {
      return "Please enter a name";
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
            Form(
              key: _updateNameFormkey,
              child: TextFormField(
                controller: nodeNameController,
                validator: (value) {
                  if (value != null && value.trim().isEmpty) {
                    return "Please enter a name";
                  }
                  if (widget.nodes.any((node) => node.nodeName == value)) {
                    return "Node name already exists";
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'New Node Name',
                  border: const OutlineInputBorder(),
                  errorText: showError ? "Node name already exists" : null,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (isLoading)
          const Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  final response = await handleEditNodeName();
                  if (context.mounted) {
                    if (response == "Please enter a name") {
                    } else if (response == "This entry already exists") {
                      setState(() {
                        showError = true;
                      });
                    } else {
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
          ),
      ],
    );
  }
}
