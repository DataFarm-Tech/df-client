import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:datafarm/widgets/bubbly_tile.dart';
import 'package:flutter/material.dart';

class PaddockView extends StatefulWidget {
  final Controller controller;
  const PaddockView({super.key, required this.controller});

  @override
  State<PaddockView> createState() => _PaddockViewState();
}

class _PaddockViewState extends State<PaddockView> {
  late List<Node> nodes;
  List<DeviceData> nodesData = List.empty(growable: true);
  List<(String, double)> tilesData = List.empty(growable: true);

  Future<void> createDashboard() async {
    print('creating dashboard');
    DateTime now = DateTime.now();
    String endDate = stringifyDateTime(DateTime(now.year, now.month, now.day, 23, 59, 59));
    String startDate = stringifyDateTime(now.subtract(const Duration(days: 7)));
    nodesData.clear();
    tilesData.clear();
    print('cleared lists');
    for (int i = 0; i < nodes.length; i++) {
      nodesData.add(await DFDataProvider().getDeviceData(
        nodes[i].nodeId,
        'Top Soil',
        startDate,
        endDate,
      ));
    }
    print('pulled data');

    // ph
    int total = 0, cnt = 0;
    for (var nodeData in nodesData) {
      cnt += nodeData.ph.length;
      for (List entry in nodeData.ph) {
        print(entry);
        total += entry[1] as int;
      }
    }

    print('start adding to tiles data');
    tilesData.add(('pH', total / ((cnt > 0) ? cnt * 1.0 : 1.0)));
    // moisture
    total = 0;
    cnt = 0;
    for (var nodeData in nodesData) {
      cnt += nodeData.moisture.length;
      for (int entry in nodeData.moisture) {
        total += entry;
      }
    }
    tilesData.add(('Moisture', total / ((cnt > 0) ? cnt * 1.0 : 1.0)));
    // dummy tiles data
    tilesData.add(('Nitrogen', 18));
    tilesData.add(('Phosphorus', 25));
    tilesData.add(('Potassium', 34));

    print('finished with tiles data');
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
                return Column(
                  children: [
                    bubblyTileCluster(tilesData.sublist(0, 2)),
                    bubblyTileCluster(tilesData.sublist(2)),
                    Flexible(
                      child: ListView.builder(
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
                      ),
                    ),
                  ],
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
