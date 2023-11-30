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
      // backgroundColor: Colors.black12,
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
                  child: SingleChildScrollView(
                    child: DataBody(
                      deviceData: deviceData,
                    ),
                  ));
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

class DataBody extends StatefulWidget {
  final DeviceData deviceData;
  const DataBody({super.key, required this.deviceData});

  @override
  State<DataBody> createState() => _DataBodyState();
}

class _DataBodyState extends State<DataBody> {
  Sensors sensorView = Sensors.pH;

  List<dynamic> extractSensorData(DeviceData deviceData, Sensors sensorView) {
    if (sensorView == Sensors.pH) {
      return widget.deviceData.ph;
    } else {
      return widget.deviceData.moisture;
    }
  }

  String extractSensorName(DeviceData deviceData, Sensors sensorView) {
    if (sensorView == Sensors.pH) {
      return 'pH';
    } else {
      return 'Moisture';
    }
  }

  double extractSensorReading(String e) {
    e = e.substring(1, e.length - 1);
    return double.parse(e.split(', ')[1]);
  }

  @override
  Widget build(BuildContext context) {
    final sensorData = extractSensorData(widget.deviceData, sensorView);
    final sensorName = extractSensorName(widget.deviceData, sensorView);
    final sensorReading = extractSensorReading(sensorData.first.toString());

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          SegmentedButton<Sensors>(
            showSelectedIcon: false,
            style: ButtonStyle(
              overlayColor: MaterialStatePropertyAll(MyTheme.primaryColor),
            ),
            segments: const <ButtonSegment<Sensors>>[
              ButtonSegment<Sensors>(
                value: Sensors.pH,
                label: Text('pH'),
              ),
              ButtonSegment<Sensors>(
                value: Sensors.moisture,
                label: Text('moisture'),
              ),
            ],
            selected: <Sensors>{sensorView},
            onSelectionChanged: (Set<Sensors> newSelection) {
              setState(() {
                sensorView = newSelection.first;
              });
            },
          ),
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
    print('BUILDING MYCHART');
    List<FlSpot> spots = sensorData.map((e) {
      var tmp = e.toString();
      tmp = tmp.substring(1, tmp.length - 1);
      var output = tmp.split(', ');
      var x = DateTime.parse(output[0]).millisecond.toDouble();
      var y = double.parse(output[1]);
      print(x);
      print(y);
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
    print('BUILDING LINECHART');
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
