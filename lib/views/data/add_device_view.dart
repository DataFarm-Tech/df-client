import 'dart:async';

import 'package:datafarm/constants/app_contansts.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/dialogs/add_paddock_dialog.dart';
import 'package:datafarm/utils/dialogs/bridge_not_config_dialog.dart';
import 'package:datafarm/widgets/location_toggle_bar.dart';
import 'package:flutter/material.dart';

class AddDeviceView extends StatefulWidget {
  final List<Paddock> userPaddocks;
  const AddDeviceView({super.key, required this.userPaddocks});

  @override
  State<AddDeviceView> createState() => _AddDeviceViewState();
}

class _AddDeviceViewState extends State<AddDeviceView> {
  // text fields controller
  late final TextEditingController _serialNum;
  late final TextEditingController _nodeName;

  //form keys
  final _addDeviceFormkey = GlobalKey<FormState>();

  //to store api response after adding new node
  bool _isLoading = false; //bool variable created
  final bool _isLoadingPaddock = false; //bool variable created

  List<Paddock> userPaddocks = [];
  late Future<List<DropdownMenuItem<String>>> _paddockDropDown;
  late List<String?> _paddockDropDownString;

  //currently selected paddock in the dropdown
  String? paddock;
  // To store the previous paddock before changing to "Add Paddock"
  String? previousPaddock;

  void updatePaddockStateOnCancel() {
    setState(() {
      paddock = previousPaddock;
    });
  }

  @override
  void initState() {
    super.initState();
    // assigning the controllers as promised
    _serialNum = TextEditingController();
    _nodeName = TextEditingController();
    _paddockDropDownString = <String?>[];
    _paddockDropDown = getPaddockDropdownItems();
  }

  @override
  void dispose() {
    _serialNum.dispose();
    _nodeName.dispose();
    super.dispose();
  }

  // Adds an "Add Paddock" option at the bottom of drop down
  void addAddPaddockDropdownItem(List<DropdownMenuItem<String>> items) {
    items.add(const DropdownMenuItem<String>(
      value: 'Add Paddock',
      child: Row(
        children: [
          Icon(Icons.add, color: Color.fromARGB(255, 243, 33, 96)), // Plus icon
          SizedBox(width: 5), // Add some space between icon and text
          Text(
            'Add Paddock',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ));
  }

  //func to get drop down widgets for paddock dropdown
  Future<List<DropdownMenuItem<String>>> getPaddockDropdownItems() async {
    try {
      userPaddocks = widget.userPaddocks;

      // Create a list of DropdownMenuItem widgets with the values from the userPaddocks list as strings
      List<DropdownMenuItem<String>> items = userPaddocks.map((Paddock userPaddock) {
        return DropdownMenuItem<String>(
          value: userPaddock.paddockName,
          child: Text(userPaddock.paddockName),
        );
      }).toList();

      //check if user has no paddocks
      if (userPaddocks.isEmpty) {
        // Pass the items list to the function to add "Add Paddock" option
        addAddPaddockDropdownItem(items);
        // paddock = "Create new paddock"
        return items;
      }

      // Pass the items list to the function to add "Add Paddock" option
      addAddPaddockDropdownItem(items);

      paddock = userPaddocks[0].paddockName;
      // Extract the values from the items
      _paddockDropDownString = items.map((item) => item.value).toList();
      return items;
    } catch (e) {
      // Handle the exception as per your requirement
      // You might want to return an empty list or rethrow the exception
      rethrow;
    }
  }

  //to add new item to drop down paddocks
  Future<List<DropdownMenuItem<String>>> appendToPaddockDropdownItems(String newPaddockName) async {
    List<DropdownMenuItem<String>> items = await _paddockDropDown;
    // Insert the new item just before the last item
    int lastIndex;
    lastIndex = items.length - 1;
    items.insert(
      lastIndex,
      DropdownMenuItem<String>(
        value: newPaddockName,
        child: Text(newPaddockName),
      ),
    );
    //update the list of string in the drop down
    _paddockDropDownString = items.map((item) => item.value).toList();

    setState(() {
      paddock = newPaddockName;
    });

    //clear text field
    // newPaddockName = '';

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
            paddockDropDownString: _paddockDropDownString,
            updatePaddockStateOnCancelCallback: updatePaddockStateOnCancel);
      },
    );
  }

  //handle add device click
  Future<String> handleAddDevice() async {
    try {
      if (_addDeviceFormkey.currentState != null && _addDeviceFormkey.currentState!.validate()) {
        //check if user has paddock selected
        if (paddock == null) {
          return "Please create a paddock";
        }
        //get location coordinates
        String locationCoord =
            await SaveLocToggleBar.toggleBarKey.currentState?.getCoordinates() ?? "disabled";

        final response = await DFDataProvider().postNewNode(
            _serialNum.text,
            FirebaseAuthProvider().currentUser!.email,
            _nodeName.text,
            locationCoord,
            paddock!,
            await AppSettings().getBridgeId());
        return response.body;
      }
      return ""; // Return an empty string if validation fails
    } on TimeoutException catch (_) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  //to display popup after adding device
  Future<void> _showSuccessDialog(String res) async {
    res = res.replaceAll('"', '');

    String title = "";
    //request was successful
    if (res.toLowerCase().contains('successfully')) {
      title = "Successful";
    } else {
      title = "Failed";
    }
    await showDialog(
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
                    if (!_isLoadingPaddock)
                      FutureBuilder(
                          future: _paddockDropDown,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const CircularProgressIndicator(); // Show a loader while data is being fetched
                            } else if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            } else {
                              return DropdownButtonFormField<String>(
                                value: paddock,
                                onChanged: (String? newValue) {
                                  // When a new item is selected from the dropdown
                                  if (newValue != 'Add Paddock') {
                                    paddock = newValue;
                                  } else {
                                    previousPaddock = paddock;
                                    setState(() {
                                      paddock = null;
                                    });
                                    _handleAddPaddockBtnClick(
                                        context); // Handle the "Add Paddock" action here
                                  }
                                },
                                items: snapshot.data ?? [],
                                decoration: InputDecoration(
                                  labelText:
                                      paddock == null ? 'Create New Paddock' : 'Select Paddock',
                                  border: const OutlineInputBorder(),
                                ),
                              );
                            }
                          })
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SaveLocToggleBar(key: SaveLocToggleBar.toggleBarKey),
              Column(
                children: [
                  Center(
                    child: !_isLoading
                        ? ElevatedButton(
                            onPressed: () async {
                              setState(() {
                                _isLoading = true;
                              });

                              if (await AppSettings().getBridgeId() == defaultBridgeId) {
                                if (context.mounted) {
                                  await showBridgeIdNotConfiguredDialog(context);
                                }
                              } else {
                                String res = await handleAddDevice();
                                setState(() {
                                  _isLoading = false;
                                });
                                if (res != "") {
                                  await _showSuccessDialog(res);
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                  }
                                }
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
