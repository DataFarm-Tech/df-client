import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/delete_dialog.dart';
import 'package:datafarm/utils/dialogs/export_data_on_delete_dialog.dart';
import 'package:datafarm/utils/dialogs/export_email_response.dart';
import 'package:datafarm/widgets/data_graphic.dart';
import 'package:flutter/material.dart';

enum MenuAction { delete, export }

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

  @override
  void initState() {
    deviceData = DFDataProvider().getDeviceData(widget.nodeId);
    super.initState();
  }

  Future<void> refresh() async {
    deviceData = DFDataProvider().getDeviceData(widget.nodeId);
  }

  Future<String> handleExportData() async {
    setState(() {
      isLoading = true;
    });

    final res = await DFDataProvider().exportNodeData(widget.nodeId);

    setState(() {
      isLoading = false;
    });

    return res.body;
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
                        value: MenuAction.delete,
                        // user displayed text
                        child: Text('Delete'),
                      ),
                      PopupMenuItem<MenuAction>(
                        // parameter value
                        value: MenuAction.export,
                        // user displayed text
                        child: Text('Export Data'),
                      ),
                    ];
                  },
                  onSelected: (value) async {
                    switch (value) {
                      case MenuAction.delete:
                        final shouldDelete = await showDeleteDialog(context);
                        if (shouldDelete) {
                          String emailRes = '';

                          //display export data or not dialog
                          if (!context.mounted) return;
                          final shouldExport =
                              await showExportDataDialog(context);
                          if (shouldExport) {
                            emailRes = await handleExportData();
                          }

                          setState(() {
                            isLoading = true;
                          });
                          // Delete API call, Code goes here
                          DFDataProvider()
                              .deleteNode(widget.nodeId)
                              .then((res) async {
                            //handle dialog response for user based on user selections
                            String message;
                            if (shouldExport && shouldDelete) {
                              message = "${res.body} and $emailRes";
                            } else {
                              message = res.body;
                            }

                            //display dialog confirming email has been send
                            await showExportEmailResponseDialog(
                                context, message);
                            //navigate back to devices view
                            if (!context.mounted) return;
                            Navigator.of(context).pop();

                            setState(() {
                              isLoading = false;
                            });
                          });
                        }
                      case MenuAction.export:
                        if (await showExportDataDialog(context)) {
                          final emailRes = await handleExportData();
                          if (!context.mounted) return;
                          await showExportEmailResponseDialog(
                              context, emailRes);
                        }
                    }
                  },
                )
              ],
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'pH'),
                  Tab(text: 'Moisture'),
                ],
              ),
            ),
            body: FutureBuilder<DeviceData>(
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
                                const Text("No pH data available in node"),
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
                } else if (!snapshot.hasData) {
                  return const Text('No data');
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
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
