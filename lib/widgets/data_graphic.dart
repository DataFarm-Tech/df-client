import 'package:datafarm/widgets/bar_chart.dart';
import 'package:datafarm/widgets/line_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DataGraphicWidget extends StatelessWidget {
  final List<dynamic> sensorData;
  final String sensorName;
  const DataGraphicWidget({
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
          child: MyChart(
            sensorData: sensorData,
            sensorName: sensorName,
          ),
        ),
        Card(
          child: ListTile(
            title: Text(
              'Current $sensorName: $sensorReading',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }
}

class MyChart extends StatelessWidget {
  final List<dynamic> sensorData;
  final String sensorName;
  const MyChart({super.key, required this.sensorData, required this.sensorName});

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = sensorData.map((e) {
      var tmp = e.toString();
      tmp = tmp.substring(1, tmp.length - 1);
      var output = tmp.split(', ');
      var x = DateTime.parse(output[0]).millisecondsSinceEpoch / 1000.0;
      var y = double.parse(output[1]);
      if (sensorName == 'Moisture') y *= 9;
      return FlSpot(x, y);
    }).toList();

    spots.sort((a, b) => a.x.compareTo(b.x));
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      width: MediaQuery.of(context).size.width,
      // child: LineChartWidget(
      child: BarChartWidget(
        spots: spots,
        dataType: sensorName,
      ),
    );
  }
}
