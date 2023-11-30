import 'dart:async';

import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class AddDeviceView extends StatefulWidget {
  const AddDeviceView({super.key});

  @override
  State<AddDeviceView> createState() => _AddDeviceViewState();
}

class _AddDeviceViewState extends State<AddDeviceView> {
  // text fields controller
  late final TextEditingController _serialNum;
  late final TextEditingController _nodeName;

  //for location data
  bool saveLocationToggle = false;
  String locationCoord = "disabled";

  //TODO get paddock list from users table
  List<String> userPaddocks = ['p1', 'p2', 'p3'];
  String? paddock;

  //form key
  final _addDeviceFormkey = GlobalKey<FormState>();

  //to store api response after adding new node
  late http.Response response;
  bool _isLoading = false; //bool variable created

  //handle add device click
  Future<String> handleAddDevice() async {
    try {
      if (_addDeviceFormkey.currentState != null &&
          _addDeviceFormkey.currentState!.validate()) {
        //check if user wants to save location
        if (saveLocationToggle) {
          Position pos = await _getCurrentLoc();
          locationCoord = '${pos.latitude},${pos.longitude}';
        } else {
          locationCoord = "disabled";
        }
        final response = await DFDataProvider().postNewNode(
            _serialNum.text,
            FirebaseAuthProvider().currentUser!.email,
            _nodeName.text,
            locationCoord);
        return response.body;
      }
      return ""; // Return an empty string if validation fails
    } on TimeoutException catch (e) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  //get user location
  Future<Position> _getCurrentLoc() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, cannot process request. Disable save location and proceed.');
    }

    return await Geolocator.getCurrentPosition();
  }

  //to display popup after adding device
  void _showSuccessDialog(String res) {
    res = res.replaceAll('"', '');

    String title = "";
    //request was successful
    if (res.toLowerCase().contains('successfully')) {
      title = "Successful";
    } else {
      title = "Failed";
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(res),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    // assigning the controllers as promised
    _serialNum = TextEditingController();
    _nodeName = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _serialNum.dispose();
    _nodeName.dispose();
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
                'Enter the device details.',
                style: MyTheme.myTextStyle(),
              ),
              const SizedBox(height: 20),
              Form(
                key: _addDeviceFormkey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _serialNum,
                      validator: (value) {
                        if (value != null && value.isEmpty) {
                          return "Please enter serial number";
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
                      controller: _nodeName,
                      validator: (value) {
                        if (value != null && value.isEmpty) {
                          return "Please enter name for device";
                        }
                        return null;
                      },
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Device Name',
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: paddock,
                      onChanged: (String? newValue) {
                        // When a new item is selected from the dropdown
                        setState(() {
                          paddock = newValue;
                        });
                      },
                      items: userPaddocks.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      decoration: const InputDecoration(
                        labelText: 'Select Paddock',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Save device location',
                    style: TextStyle(fontSize: 16.0),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Switch(
                      value: saveLocationToggle,
                      activeColor: Colors.red,
                      onChanged: (bool value) {
                        setState(() {
                          saveLocationToggle = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Center(
                    child: !_isLoading
                        ? ElevatedButton(
                            onPressed: () async {
                              setState(() {
                                _isLoading = true;
                              });

                              String res = await handleAddDevice();
                              setState(() {
                                _isLoading = false;
                              });
                              if (res != "") {
                                _showSuccessDialog(res);
                              }
                            },
                            child: const Text('Add'),
                          )
                        : const CircularProgressIndicator(),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
