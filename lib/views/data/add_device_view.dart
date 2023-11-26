import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:flutter/material.dart';

class AddDeviceView extends StatefulWidget {
  const AddDeviceView({super.key});

  @override
  State<AddDeviceView> createState() => _AddDeviceViewState();
}

class _AddDeviceViewState extends State<AddDeviceView> {
  // text fields controller
  late final TextEditingController _serialNum;
  late final TextEditingController _password;

  //form key
  final _addDeviceFormkey = GlobalKey<FormState>();

  //to store api response after adding new node
  late final String response;

  //handle add device click
  void handleAddDevice() async {
    if (_addDeviceFormkey.currentState != null &&
        _addDeviceFormkey.currentState!.validate()) {
      DFDataProvider().postNewNode(
          _serialNum.text, FirebaseAuthProvider().currentUser!.email);
    } else {}
  }

  @override
  void initState() {
    // assigning the controllers as promised
    _serialNum = TextEditingController();
    _password = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _serialNum.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Device'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the device serial number and password.',
                style: MyTheme.myTextStyle(),
              ),
              const SizedBox(height: 20),
              Form(
                key: _addDeviceFormkey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _serialNum,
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
                      controller: _password,
                      validator: (value) {
                        if (value != null && value.isEmpty) {
                          return "Please type your password";
                        }
                        return null;
                      },
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    handleAddDevice();

                    // print(response);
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
}
