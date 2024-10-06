import 'dart:async';

import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:flutter/material.dart';

class AddPaddockView extends StatefulWidget {
  const AddPaddockView({super.key});

  @override
  State<AddPaddockView> createState() => _AddPaddockViewState();
}

class _AddPaddockViewState extends State<AddPaddockView> {
  // text fields controller
  late final TextEditingController paddockIdController;
  late final TextEditingController paddockNameController;

  @override
  void initState() {
    super.initState();
    // assigning the controllers as promised
    paddockIdController = TextEditingController();
    paddockNameController = TextEditingController();
  }

  @override
  void dispose() {
    paddockIdController.dispose();
    paddockNameController.dispose();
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
                      controller: paddockIdController,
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
                      controller: paddockNameController,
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
                    await addPaddock(
                      Paddock(
                        paddockId: paddockIdController.text,
                        paddockName: paddockNameController.text,
                      ),
                    );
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

  Future<void> addPaddock(Paddock paddock) {
    return Future.delayed(const Duration(seconds: 1));
  }
}
