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
  late final TextEditingController _newPaddockName;

  //form key for adding new paddock
  final _addPaddockFormkey = GlobalKey<FormState>();

  //for location data
  bool saveLocationToggle = false;
  String locationCoord = "disabled";

  //TODO get paddock list from users table
  List<String> userPaddocks = [];
  late Future<List<DropdownMenuItem<String>>> _paddockDropDown;
  late List<String?> _paddockDropDownString;

  //currently selected paddock in the dropdown
  String? paddock;
  // To store the previous paddock before changing to "Add Paddock"
  String? previousPaddock;

  //to check if

  @override
  void initState() {
    super.initState();
    // assigning the controllers as promised
    _serialNum = TextEditingController();
    _nodeName = TextEditingController();
    _newPaddockName = TextEditingController();
    _paddockDropDownString = <String?>[];
    _paddockDropDown = getPaddockDropdownItems();
  }

  @override
  void dispose() {
    _serialNum.dispose();
    _nodeName.dispose();
    _newPaddockName.dispose();
    super.dispose();
  }

  //func to get drop down widgets for paddock dropdown
  Future<List<DropdownMenuItem<String>>> getPaddockDropdownItems() async {
    try {
      userPaddocks = await DFDataProvider()
          .getUserPaddocks(FirebaseAuthProvider().currentUser!.email);

      //check if user has no paddocks
      if (userPaddocks.isEmpty) {
        return Future.value([]);
      }
      List<DropdownMenuItem<String>> items = userPaddocks.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList();

      // Add an "Add Paddock" option at the bottom
      items.add(
        const DropdownMenuItem<String>(
          value: 'Add Paddock',
          child: Row(
            children: [
              Icon(Icons.add,
                  color: Color.fromARGB(255, 243, 33, 96)), // Plus icon
              SizedBox(width: 5), // Add some space between icon and text
              Text(
                'Add Paddock',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );

      paddock = userPaddocks[0];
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
  Future<List<DropdownMenuItem<String>>> appendToPaddockDropdownItems() async {
    List<DropdownMenuItem<String>> items = await _paddockDropDown;
    // Insert the new item just before the last item
    int lastIndex;
    if(items.isEmpty){
      lastIndex = 0;
    }
    else{
      lastIndex= items.length - 1;
    }  
    items.insert(
      lastIndex,
      DropdownMenuItem<String>(
        value: _newPaddockName.text,
        child: Text(_newPaddockName.text),
      ),
    );
    //add "Add Paddock" option at the bottom after newly created paddock
    if(lastIndex==0){
      items.add(
        const DropdownMenuItem<String>(
          value: 'Add Paddock',
          child: Row(
            children: [
              Icon(Icons.add,
                  color: Color.fromARGB(255, 243, 33, 96)), // Plus icon
              SizedBox(width: 5), // Add some space between icon and text
              Text(
                'Add Paddock',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }
    //update the list of string in the drop down
    _paddockDropDownString = items.map((item) => item.value).toList();

    setState(() {
      paddock = _newPaddockName.text;
    });

    //clear text field
    _newPaddockName.text = '';

    return items;
  }

  //to handle add paddock button click
  void _handleAddPaddockBtnClick(BuildContext context) {
    // Handle the "Add Paddock" action here
    // For example, show a dialog or navigate to a screen for adding a paddock
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Paddock'),

          // Add your dialog content or UI for adding a paddock here
          content: IntrinsicHeight(
            child: Form(
              key: _addPaddockFormkey,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _newPaddockName,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "Please enter a name";
                      }
                      else if(_paddockDropDownString.isNotEmpty){
                       if (_paddockDropDownString.contains(value)) {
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
                if (_addPaddockFormkey.currentState != null &&
                    _addPaddockFormkey.currentState!.validate()) {
                  setState(() {
                    _isLoadingPaddock = true;
                  });

                  Navigator.pop(context, true);

                  //handle adding new paddock
                  final response = await handlePostPaddock();
                  if (response.contains("successfully added")) {
                    setState(() {
                      appendToPaddockDropdownItems();
                    });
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
                setState(() {
                  paddock = previousPaddock;
                });
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  //form key
  final _addDeviceFormkey = GlobalKey<FormState>();

  //to store api response after adding new node
  late http.Response response;
  bool _isLoading = false; //bool variable created
  bool _isLoadingPaddock = false; //bool variable created

  //handle add device click
  Future<String> handleAddDevice() async {
    try {
      if (_addDeviceFormkey.currentState != null &&
          _addDeviceFormkey.currentState!.validate()) {
        //check if user has paddock selected
        if (paddock == null) {
          return "Please create a paddock";
        }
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
            locationCoord,
            paddock!);
        return response.body;
      }
      return ""; // Return an empty string if validation fails
    } on TimeoutException catch (_) {
      return "Request timed out";
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  //handle adding new paddock
  Future<String> handlePostPaddock() async {
    try {
      final response = await DFDataProvider().postNewPaddock(
          _newPaddockName.text, FirebaseAuthProvider().currentUser!.email);
      return response.body;
    } on TimeoutException catch (_) {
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
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircularProgressIndicator(); // Show a loader while data is being fetched
                            } else if (snapshot.hasError) {
                              return Text('Error: ${snapshot.error}');
                            } else if (snapshot.data!.isEmpty) {
                              return Container(
                                alignment: Alignment.centerLeft,
                                child: OutlinedButton(
                                  child: const Text(
                                    "Create new Paddock",
                                    style: TextStyle(),
                                  ),
                                  onPressed: () {
                                    _handleAddPaddockBtnClick(context);
                                  },
                                ),
                              );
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
                                decoration: const InputDecoration(
                                  labelText: 'Select Paddock',
                                  border: OutlineInputBorder(),
                                ),
                              );
                            }
                          })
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
