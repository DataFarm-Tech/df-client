import 'dart:async';

import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/dialogs/add_paddock_dialog.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:datafarm/utils/providers/location_provider.dart';
import 'package:flutter/material.dart';

class AddSensorView extends StatefulWidget {
  final List<Controller> userPaddocks;

  const AddSensorView({super.key, required this.userPaddocks});

  @override
  State<AddSensorView> createState() => _AddSensorViewState();
}

class _AddSensorViewState extends State<AddSensorView> {
  // text fields controller
  late final TextEditingController _nodeId;
  late final TextEditingController _nodeName;
  final LocationCoords _locationCoords = LocationCoords(0.0, 0.0);
  bool _saveLocationToggle = false;

  List<Controller> userPaddocks = [];
  late Future<List<DropdownMenuItem<String>>> _paddockDropDown;
  late List<String?> _paddockDropDownStrings;

  //currently selected paddock in the dropdown
  String? selectedPaddock;
  // To store the previous paddock before changing to "Add Paddock"
  String? previousPaddock;

  void updatePaddockStateOnCancel() {
    setState(() {
      selectedPaddock = previousPaddock;
    });
  }

  @override
  void initState() {
    super.initState();
    // assigning the controllers as promised
    _nodeId = TextEditingController();
    _nodeName = TextEditingController();
    _paddockDropDownStrings = <String?>[];
    _paddockDropDown = getPaddockDropdownItems();
    MyLocationProvider().getLocation(_locationCoords);
  }

  @override
  void dispose() {
    _nodeId.dispose();
    _nodeName.dispose();
    super.dispose();
  }

  //func to get drop down widgets for paddock dropdown
  Future<List<DropdownMenuItem<String>>> getPaddockDropdownItems() async {
    try {
      userPaddocks = widget.userPaddocks;

      // Create a list of DropdownMenuItem widgets with the values from the userPaddocks list as strings
      List<DropdownMenuItem<String>> items = userPaddocks.map((Controller userPaddock) {
        return DropdownMenuItem<String>(
          value: userPaddock.controllerId,
          child: Text(userPaddock.controllerName),
        );
      }).toList();

      selectedPaddock = userPaddocks[0].controllerId;
      // Extract the values from the items
      _paddockDropDownStrings = items.map((item) => item.value).toList();
      return items;
    } catch (e) {
      // Handle the exception as per your requirement
      // You might want to return an empty list or rethrow the exception
      rethrow;
    }
  }

  //to add new item to drop down paddocks
  Future<List<DropdownMenuItem<String>>> appendToPaddockDropdownItems(String newPaddockId) async {
    List<DropdownMenuItem<String>> items = await _paddockDropDown;
    // Insert the new item just before the last item
    int lastIndex;
    lastIndex = items.length - 1;
    items.insert(
      lastIndex,
      DropdownMenuItem<String>(
        value: newPaddockId,
        child: Text(newPaddockId),
      ),
    );
    //update the list of string in the drop down
    _paddockDropDownStrings = items.map((item) => item.value).toList();

    setState(() {
      selectedPaddock = newPaddockId;
    });

    return items;
  }

  //to handle add paddock button click
  void _handleAddPaddockBtnClick(BuildContext context) {
    // Handle the "Add Paddock" action here
    // For example, show a dialog or navigate to a screen for adding a paddock
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AddPaddockDialog(
            appendToPaddockDropdownItemsCallback: appendToPaddockDropdownItems,
            paddockDropDownString: _paddockDropDownStrings,
            updatePaddockStateOnCancelCallback: updatePaddockStateOnCancel);
      },
    );
  }

  //handle add device click
  Future<String> handleAddDevice() async {
    try {
      //check if user has paddock selected
      if (selectedPaddock == null) {
        return "Please create a paddock";
      }

      final response = await DFDataProvider().postNewNode(
        _nodeId.text,
        FirebaseAuthProvider().currentUser!.email,
        _nodeName.text,
        _locationCoords.toString(),
        selectedPaddock!,
        'hgtrrr',
      );
      return response.body;
    } on TimeoutException catch (_) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Sensor Device'),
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
                    FutureBuilder(
                        future: _paddockDropDown,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const CircularProgressIndicator(); // Show a loader while data is being fetched
                          } else if (snapshot.hasError) {
                            return Text('Error: ${snapshot.error}');
                          } else {
                            return DropdownButtonFormField<String>(
                              value: selectedPaddock,
                              onChanged: (String? newValue) {
                                // When a new item is selected from the dropdown
                                if (newValue != 'Add Paddock') {
                                  selectedPaddock = newValue;
                                } else {
                                  previousPaddock = selectedPaddock;
                                  setState(() {
                                    selectedPaddock = null;
                                  });
                                  _handleAddPaddockBtnClick(
                                      context); // Handle the "Add Paddock" action here
                                }
                              },
                              items: snapshot.data ?? [],
                              decoration: InputDecoration(
                                labelText: selectedPaddock == null
                                    ? 'Create New Paddock'
                                    : 'Select Paddock',
                                border: const OutlineInputBorder(),
                              ),
                            );
                          }
                        }),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nodeId,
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
                      value: _saveLocationToggle,
                      onChanged: (bool value) async {
                        setState(() {
                          _saveLocationToggle = value;
                        });
                        if (_saveLocationToggle) {
                          await MyLocationProvider().getLocation(_locationCoords);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    String response = await handleAddDevice();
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
}
