import 'dart:async';

import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:flutter/material.dart';

class AddPaddockDialog extends StatefulWidget {
  final Function(String pName) appendToPaddockDropdownItemsCallback;
  final Function() updatePaddockStateOnCancelCallback;
  final List<String?> paddockDropDownString;

  const AddPaddockDialog({
    Key? key,
    required this.appendToPaddockDropdownItemsCallback,
    required this.updatePaddockStateOnCancelCallback,
    required this.paddockDropDownString,
  }) : super(key: key);

  @override
  AddPaddockDialogState createState() => AddPaddockDialogState();
}

class AddPaddockDialogState extends State<AddPaddockDialog> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController newPaddockNameController =
      TextEditingController();
  bool _isLoadingPaddock = false;

  //handle adding new paddock
  Future<String> handlePostPaddock() async {
    try {
      final response = await DFDataProvider().postNewPaddock(
          newPaddockNameController.text,
          FirebaseAuthProvider().currentUser!.email);
      return response.body;
    } on TimeoutException catch (_) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Paddock'),
      content: IntrinsicHeight(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              TextFormField(
                controller: newPaddockNameController,
                validator: (value) {
                  if (value != null && value.isEmpty) {
                    return "Please enter a name";
                  } else if (widget.paddockDropDownString.isNotEmpty) {
                    if (widget.paddockDropDownString.contains(value)) {
                      return 'Paddock already exists';
                    }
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
          onPressed: () async {
            //validate new paddock name
            if (formKey.currentState != null &&
                formKey.currentState!.validate()) {
              setState(() {
                _isLoadingPaddock = true;
              });

              Navigator.pop(context, true);

              //handle adding new paddock
              final response = await handlePostPaddock();
              if (response.contains("successfully added")) {
                widget.appendToPaddockDropdownItemsCallback(
                    newPaddockNameController.text);
                //clear text field.
                // newPaddockNameController.clear();
              }

              setState(() {
                // _paddockDropDown = await getPaddockDropdownItems();

                _isLoadingPaddock = false;
              });
            }
          },
          child: _isLoadingPaddock
              ? const CircularProgressIndicator()
              : const Text('Add'),
        ),
        TextButton(
          onPressed: () {
            //call func to update state in parent widget
            widget.updatePaddockStateOnCancelCallback();
            Navigator.pop(context, false);
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
