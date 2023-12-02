import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:datafarm/utils/dialogs/delete_dialog.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

enum MenuAction { delete }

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
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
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
                  )
                ];
              },
              onSelected: (value) async {
                switch (value) {
                  case MenuAction.delete:
                    final shoulddelete = await showDeleteDialog(context);
                    if (shoulddelete) {}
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
                          DataBody(
                            sensorData: deviceData.ph,
                            sensorName: 'pH',
                          ),
                          DataBody(
                            sensorData: deviceData.moisture,
                            sensorName: 'Moisture',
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
    final sensorReading = extractSensorReading(sensorData.last.toString());

    return Column(
      children: [
        Card(
          child: ListTile(
            title: Text(
              '$sensorName $sensorReading',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ),
        Card(
          child: MyChart(
            sensorData: sensorData,
          ),
        ),
      ],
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
      var x = DateTime.parse(output[0]).millisecondsSinceEpoch / 1000.0;
      var y = double.parse(output[1]);
      return FlSpot(x, y);
    }).toList();

    spots.sort((a, b) => a.x.compareTo(b.x));

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 32, 0),
      child: LineChart(
        LineChartData(
            lineBarsData: [
              LineChartBarData(
                  // isCurved: true,
                  spots: spots,
                  color: MyTheme.primaryColor,
                  isCurved: true,
                  barWidth: 4,
                  belowBarData: BarAreaData(
                    show: true,
                    color: MyTheme.primaryColor.withOpacity(0.6),
                  )),
            ],
            titlesData: const FlTitlesData(
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: false,
                  ),
                ))),
      ),
    );
  }
}

enum Sensors { pH, moisture }
