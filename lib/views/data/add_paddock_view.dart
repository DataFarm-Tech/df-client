import 'dart:async';

import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:flutter/material.dart';

class AddPaddockView extends StatefulWidget {
  const AddPaddockView({super.key});

  @override
  State<AddPaddockView> createState() => _AddPaddockViewState();
}

class _AddPaddockViewState extends State<AddPaddockView> {
  // text fields controller
  late final TextEditingController controllerIdController;
  late final TextEditingController controllerNameController;

  @override
  void initState() {
    super.initState();
    // assigning the controllers as promised
    controllerIdController = TextEditingController();
    controllerNameController = TextEditingController();
  }

  @override
  void dispose() {
    controllerIdController.dispose();
    controllerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Paddock'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the device details.',
                style: MyTheme.myTextStyle(),
              ),
              const SizedBox(height: 20),
              Form(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: controllerIdController,
                      validator: (value) {
                        if (value != null && value.isEmpty) {
                          return "Enter the Paddock Controller serial number";
                        }
                        return null;
                      },
                      enableSuggestions: false,
                      autocorrect: false,
                      autofocus: true,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Serial Number',
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: controllerNameController,
                      validator: (value) {
                        if (value != null && value.isEmpty) {
                          return "Please enter name for the paddock";
                        }
                        return null;
                      },
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Paddock Name',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    final response = await addController(
                      Controller(
                        controllerId: controllerIdController.text,
                        controllerName: controllerNameController.text,
                      ),
                    );
                    if (response.isNotEmpty) {
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          mySnackBar(response),
                        );
                      }
                    }
                  },
                  child: const Text('Add'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<String> addController(Controller controller) async {
    final response = await DFDataProvider().postUserController(
      controller.controllerId,
      controller.controllerName,
      FirebaseAuthProvider().currentUser!.email,
    );

    print(response);

    return response;
  }
}
