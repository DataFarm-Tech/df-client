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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        // backgroundColor: Colors.black12,
        appBar: AppBar(
          title: Text('Device ${widget.nodeId}'),
          actions: const [
            Icon(
              Icons.circle,
              color: Colors.green,
            )
          ],
          bottom: const TabBar(tabs: [
            Tab(text: 'pH'),
            Tab(text: 'Moisture'),
          ]),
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
                          DataBody(
                            sensorData: deviceData.ph,
                            sensorName: 'pH',
                          ),
                          DataBody(
                            sensorData: deviceData.ph,
                            sensorName: 'pH',
                          ),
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
    );
  }
}

class DataBody extends StatelessWidget {
  final List<dynamic> sensorData;
  final String sensorName;
  const DataBody({
    super.key,
    required this.sensorData,
    required this.sensorName,
  });

  double extractSensorReading(String e) {
    e = e.substring(1, e.length - 1);
    return double.parse(e.split(', ')[1]);
  }

  @override
  Widget build(BuildContext context) {
    final sensorReading = extractSensorReading(sensorData.first.toString());

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: ListTile(
                title: Text(
              '$sensorName $sensorReading',
              style: const TextStyle(fontWeight: FontWeight.w500),
            )),
          ),
          MyChart(
            sensorData: sensorData,
          ),
        ],
      ),
    );
  }
}

class MyChart extends StatelessWidget {
  final List<dynamic> sensorData;
  const MyChart({super.key, required this.sensorData});

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = sensorData.map((e) {
      var tmp = e.toString();
      tmp = tmp.substring(1, tmp.length - 1);
      var output = tmp.split(', ');
      var x = DateTime.parse(output[0]).millisecond.toDouble();
      var y = double.parse(output[1]);
      return FlSpot(x, y);
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      child: LineChartWidget(
        spots: spots,
      ),
    );
  }
}

class LineChartWidget extends StatelessWidget {
  final List<FlSpot> spots;
  const LineChartWidget({super.key, required this.spots});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: MyTheme.primaryColor,
          ),
        ],
      ),
    );
  }
}

enum Sensors { pH, moisture }
