import 'dart:async';

import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/delete_dialog.dart';
import 'package:datafarm/utils/dialogs/edit_node_name_dialog.dart';
import 'package:datafarm/utils/dialogs/error_dialog.dart';
import 'package:datafarm/utils/dialogs/timeout_dialog.dart';
import 'package:datafarm/utils/generics/custom_dropdown.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:datafarm/widgets/data_graphic.dart';
import 'package:flutter/material.dart';

enum MenuAction { edit, delete }

class DeviceDataView extends StatefulWidget {
  // final DeviceData deviceData;
  final String nodeId;

  const DeviceDataView({super.key, required this.nodeId});

  @override
  State<DeviceDataView> createState() => _DeviceDataViewState();
}

class _DeviceDataViewState extends State<DeviceDataView> {
  late Future<DeviceData> deviceData;

  //for the dropdown
  List<String> levels = ["Top Soil", "Middle Soil", "Bottom Soil"];
  String selectedLevel = "Top Soil";

  late DateTime startDate, endDate;

  void _setInitialWeek() {
    final now = DateTime.now();
    final weekday = now.weekday;
    endDate = now;
    startDate = now.subtract(Duration(days: weekday - 1));
  }

  void _previousWeek() {
    setState(() {
      endDate = startDate.subtract(const Duration(days: 1));
      startDate = endDate.subtract(const Duration(days: 6));
    });
  }

  void _nextWeek() {
    setState(() {
      startDate = endDate.add(const Duration(days: 1));
      endDate = startDate.add(const Duration(days: 6));
    });
  }

  @override
  void initState() {
    super.initState();
    _setInitialWeek();
    deviceData = DFDataProvider().getDeviceData(
      widget.nodeId,
      selectedLevel,
      stringifyDateTime(startDate),
      stringifyDateTime(endDate),
    );
  }

  Future<void> refresh() async {
    deviceData = DFDataProvider().getDeviceData(
      widget.nodeId,
      selectedLevel,
      stringifyDateTime(startDate),
      stringifyDateTime(endDate),
    );
    // await deviceData; // Await the Future to wait for completion
  }

  Future<void> handleDeleteDevice(BuildContext context) async {
    final shouldDelete = await showDeleteDeviceDialog(context);
    if (shouldDelete) {
      try {
        // Delete API call, Code goes here
        final res = await DFDataProvider().deleteNode(widget.nodeId);

        // navigate back to devices view
        if (context.mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            mySnackBar(res.body),
          );
        }
      } on TimeoutException catch (_) {
        // show dialog for timeout
        if (context.mounted) {
          await showTimeoutDialog(context);
        }
      } catch (e) {
        // Handle other exceptions
        if (context.mounted) {
          await showErrorDialog(context, e.toString());
        }
      }
    }
  }

  Future<void> handleEditDevice(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return EditNodeNameDialog(nodeId: widget.nodeId);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        DefaultTabController(
          length: 2,
          child: Scaffold(
            // backgroundColor: Colors.black12,
            appBar: AppBar(
              title: Text('Device ${widget.nodeId}'),
              actions: [
                const Icon(
                  Icons.circle,
                  color: Colors.green,
                ),
                PopupMenuButton<MenuAction>(
                  itemBuilder: (context) {
                    return const [
                      PopupMenuItem<MenuAction>(
                        // parameter value
                        value: MenuAction.edit,
                        // user displayed text
                        child: Text('Edit'),
                      ),
                      PopupMenuItem<MenuAction>(
                        // parameter value
                        value: MenuAction.delete,
                        // user displayed text
                        child: Text('Delete'),
                      ),
                    ];
                  },
                  onSelected: (value) async {
                    switch (value) {
                      case MenuAction.edit:
                        await handleEditDevice(context);
                      case MenuAction.delete:
                        await handleDeleteDevice(context);
                    }
                  },
                ),
              ],
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'pH'),
                  Tab(text: 'Moisture'),
                ],
              ),
            ),
            body: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomDropdown(
                        items: levels,
                        selectedItem: selectedLevel,
                        onChanged: (String? value) async {
                          if (value != null) {
                            setState(() async {
                              selectedLevel = value;
                            });
                            await refresh();
                            // You can perform any actions based on the selected value here
                          }
                        }),
                    const SizedBox(width: 60.0),
                    // CustomDropdown(
                    //     items: times,
                    //     selectedItem: selectedTime,
                    //     onChanged: (String? value) async {
                    //       if (value != null) {
                    //         setState(() {
                    //           selectedTime = value;
                    //         });
                    //         await refresh();
                    //       }
                    //     }),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                        icon: const Icon(
                          Icons.arrow_left_rounded,
                          size: 48,
                        ),
                        onPressed: () async {
                          _previousWeek();
                          await refresh();
                        }),
                    Text('${stringifyDate(startDate)} - ${stringifyDate(endDate)}'),
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_right_rounded,
                        size: 48,
                      ),
                      onPressed: () async {
                        _nextWeek();
                        await refresh();
                      },
                    ),
                  ],
                ),
                Expanded(
                  child: FutureBuilder<DeviceData>(
                    future: deviceData,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final deviceData = snapshot.data!;

                        return RefreshIndicator(
                            onRefresh: refresh,
                            child: SingleChildScrollView(
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height,
                                width: MediaQuery.of(context).size.width,
                                child: TabBarView(
                                  children: [
                                    DataGraphicWidget(
                                      sensorData: deviceData.ph,
                                      sensorName: 'pH',
                                    ),
                                    DataGraphicWidget(
                                      sensorData: deviceData.moisture,
                                      sensorName: 'Moisture',
                                    )
                                  ],
                                ),
                              ),
                            ));
                      } else if (snapshot.hasError) {
                        return Text('${snapshot.error}');
                      } else {
                        return const Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum Sensors { pH, moisture }
