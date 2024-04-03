import 'dart:async';

import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/delete_dialog.dart';
import 'package:datafarm/utils/dialogs/edit_node_name_dialog.dart';
import 'package:datafarm/utils/dialogs/error_dialog.dart';
import 'package:datafarm/utils/dialogs/export_data_on_delete_dialog.dart';
import 'package:datafarm/utils/dialogs/export_email_response.dart';
import 'package:datafarm/utils/dialogs/timeout_dialog.dart';
import 'package:datafarm/utils/generics/custom_dropdown.dart';
import 'package:datafarm/utils/snackbars/snackbar.dart';
import 'package:datafarm/widgets/data_graphic.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

enum MenuAction { delete, export, rename }

class DeviceDataView extends StatefulWidget {
  // final DeviceData deviceData;
  final String nodeId;

  const DeviceDataView({super.key, required this.nodeId});

  @override
  State<DeviceDataView> createState() => _DeviceDataViewState();
}

class _DeviceDataViewState extends State<DeviceDataView> {
  late Future<DeviceData> deviceData;

  //for indicate loading for deleting device
  bool isLoading = false;

  //for the dropdown
  List<String> levels = ["Top Soil", "Middle Soil", "Bottom Soil"];
  String selectedLevel = "Top Soil";

  List<String> times = ["Past Day", "Past Week", "Past Month", "Past Year"];
  String selectedTime = "Past Year";

  @override
  void initState() {
    deviceData = DFDataProvider()
        .getDeviceDataByTime(widget.nodeId, selectedLevel, selectedTime);
    super.initState();
  }

  Future<void> refresh({bool pullDown = true}) async {
    if (!pullDown) {
      setState(() {
        isLoading = true; // Set loading to true while awaiting
      });
    }

    try {
      deviceData = DFDataProvider()
          .getDeviceDataByTime(widget.nodeId, selectedLevel, selectedTime);

      await deviceData; // Await the Future to wait for completion
    } finally {
      setState(() {
        isLoading = false; // Set loading to false after the Future is complete
      });
    }
  }

  Future<String> handleExportData(context) async {
    Response? res;
    setState(() {
      isLoading = true;
    });

    try {
      res = await DFDataProvider().exportNodeData(widget.nodeId);
    } on TimeoutException catch (_) {
      // show dialog for timeout
      if (context.mounted) {
        await showTimeoutDialog(context);
      }
    } catch (e) {
      // Handle other exceptions
      showErrorDialog(context, e.toString());
    } finally {
      setState(() {
        isLoading = false;
      });
    }

    return res!.body;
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
                        value: MenuAction.rename,
                        // user displayed text
                        child: Text('Rename'),
                      ),
                      PopupMenuItem<MenuAction>(
                        // parameter value
                        value: MenuAction.export,
                        // user displayed text
                        child: Text('Export Data'),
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
                      case MenuAction.rename:
                        await showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return EditNodeNameDialog(nodeId: widget.nodeId);
                          },
                        );
                        break;
                      case MenuAction.delete:
                        final shouldDelete =
                            await showDeleteDeviceDialog(context);
                        if (shouldDelete) {
                          String emailRes = '';

                          //display export data or not dialog
                          if (!context.mounted) return;
                          final shouldExport = await showExportDataDialog(
                              context,
                              dismissibleBool: false);
                          if (shouldExport && context.mounted) {
                            emailRes = await handleExportData(context);
                          }

                          setState(() {
                            isLoading = true;
                          });
                          try {
                            // Delete API call, Code goes here
                            await DFDataProvider()
                                .deleteNode(widget.nodeId)
                                .then((res) async {
                              // handle dialog response for user based on user selections
                              String message;
                              if (shouldExport && shouldDelete) {
                                message = "${res.body} and $emailRes";
                              } else {
                                message = res.body;
                              }

                              // display dialog confirming email has been sent
                              await showExportEmailResponseDialog(
                                  context, message);
                              // navigate back to devices view
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            });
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
                          } finally {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        }
                      case MenuAction.export:
                        if (await showExportDataDialog(context) &&
                            context.mounted) {
                          final emailRes = await handleExportData(context);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            mySnackBar(emailRes),
                          );
                        }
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
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() async {
                              selectedLevel = value;
                              await refresh(pullDown: false);
                            });
                            // You can perform any actions based on the selected value here
                          }
                        }),
                    const SizedBox(width: 60.0),
                    CustomDropdown(
                        items: times,
                        selectedItem: selectedTime,
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() async {
                              selectedTime = value;
                              await refresh(pullDown: false);
                            });
                          }
                        }),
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
                                    if (deviceData.ph.isNotEmpty)
                                      DataGraphicWidget(
                                        sensorData: deviceData.ph,
                                        sensorName: 'pH',
                                      )
                                    else
                                      const Text(
                                          "No pH data available in node"),
                                    if (deviceData.moisture.isNotEmpty)
                                      DataGraphicWidget(
                                        sensorData: deviceData.moisture,
                                        sensorName: 'Moisture',
                                      )
                                    else
                                      const Text(
                                          "No Moisture data available in node"),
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
        if (isLoading)
          Container(
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}

enum Sensors { pH, moisture }
