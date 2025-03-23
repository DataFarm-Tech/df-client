import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:flutter/material.dart';

class PaddockView extends StatefulWidget {
  final Controller controller;
  const PaddockView({super.key, required this.controller});

  @override
  State<PaddockView> createState() => _PaddockViewState();
}

class _PaddockViewState extends State<PaddockView> {
  late List<Node> nodes;
  late List<DeviceData> nodesData;
  late List<(String, double)> tilesData;

  Future<void> createDashboard() async {
    DateTime now = DateTime.now();
    String endDate = stringifyDateTime(DateTime(now.year, now.month, now.day, 23, 59, 59));
    String startDate = stringifyDateTime(now.subtract(const Duration(days: 7)));
    for (int i = 0; i < nodes.length; i++) {
      nodesData.add(await DFDataProvider().getDeviceData(
        nodes[i].nodeId,
        'Top Soil',
        startDate,
        endDate,
      ));
    }

    // ph
    int total = 0, cnt = 0;
    for (var nodeData in nodesData) {
      cnt += nodeData.ph.length;
      for (int entry in nodeData.ph) {
        total += entry;
      }
    }
    tilesData.add(('pH', total / (cnt * 1.0)));
    // moisture
    total = 0;
    cnt = 0;
    for (var nodeData in nodesData) {
      cnt += nodeData.moisture.length;
      for (int entry in nodeData.moisture) {
        total += entry;
      }
    }
    tilesData.add(('Moisture', total / (cnt * 1.0)));
    // dummy tiles data
    tilesData.add(('Nitrogen', 18));
    tilesData.add(('Phosphorus', 25));
    tilesData.add(('Potassium', 34));
  }

  Future<bool> refresh() async {
    nodes = await DFDataProvider().getControllerNodes(widget.controller.controllerId);
    await createDashboard();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.controller.controllerName),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: Center(
          child: FutureBuilder<bool>(
            future: refresh(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!) {
                return ListView.builder(
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                      child: Card(
                          elevation: 4,
                          child: ListTile(
                            title: Text(nodes[index].nodeName),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DeviceDataView(
                                    nodeId: nodes[index].nodeId,
                                  ),
                                ),
                              );
                            },
                          )),
                    );
                  },
                  itemCount: nodes.length,
                );
              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              } else {
                return const CircularProgressIndicator();
              }
            },
          ),
        ),
      ),
    );
  }
}
