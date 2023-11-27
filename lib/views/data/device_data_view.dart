import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DeviceDataView extends StatefulWidget {
  // final DeviceData deviceData;
  final String nodeId;

  const DeviceDataView({super.key, required this.nodeId});

  @override
  State<DeviceDataView> createState() => _DeviceDataViewState();
}

class _DeviceDataViewState extends State<DeviceDataView> {
  late Future<DeviceData> deviceData;

  @override
  void initState() {
    deviceData = DFDataProvider().getDeviceData(widget.nodeId);
    super.initState();
  }

  Future<void> refresh() async {
    deviceData = DFDataProvider().getDeviceData(widget.nodeId);
    // var tmpData = await DFDataProvider().getDeviceData(widget.nodeId);
    // var parsedDate = DateTime.parse(tmpData.ph[0][1].toString());
  }

  List<FlSpot> makeFLData(List<dynamic> data) {
    List<FlSpot> spots = List.empty(growable: true);
    for (var entry in data) {
      String s = entry.toString();
      s = s.substring(1, s.length - 1);
      var output = s.split(', ');
      spots.add(
        FlSpot(
          (DateTime.parse(output[0]).microsecondsSinceEpoch) / 1000.0,
          double.parse(
            output[1],
          ),
        ),
      );
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Device ${widget.nodeId}'),
        actions: const [
          Icon(
            Icons.circle,
            color: Colors.green,
          )
        ],
      ),
      body: Center(
        child: FutureBuilder<DeviceData>(
          future: deviceData,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final deviceData = snapshot.data!;
              return RefreshIndicator(
                onRefresh: refresh,
                child: CustomScrollView(slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(24.0),
                          ),
                          child: Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(padding),
                              child: Text(deviceData.ph.toString()),
                            ),
                          ),
                        ),
                        ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(24.0),
                          ),
                          child: Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(padding),
                              child: Text(
                                deviceData.moisture.toString(),
                              ),
                            ),
                          ),
                        ),
                        // LineChart(
                        //   LineChartData(
                        //     lineBarsData: [
                        //       LineChartBarData(spots: const [
                        //         FlSpot(1, 7),
                        //         FlSpot(2, 6),
                        //         FlSpot(3, 5.5),
                        //         FlSpot(4, 8),
                        //         FlSpot(5, 7.5),
                        //         FlSpot(6, 6.4),
                        //         FlSpot(7, 7.2),
                        //       ]),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ]),
              );
            } else if (snapshot.hasError) {
              return Text('${snapshot.error}');
            } else {
              return const CircularProgressIndicator();
            }
          },
        ),
      ),
    );
  }
}
