import 'package:datafarm/services/data/data_classes.dart';
import 'package:flutter/material.dart';

class DeviceDataView extends StatelessWidget {
  final DeviceData deviceData;

  const DeviceDataView({super.key, required this.deviceData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device XYZ')),
      body: Center(
        //   child: Column(
        // children: [
        //   Text(ph.toString()),
        //   Text(moisture.toString()),
        // ],
        child: Column(
          children: [
            Text(deviceData.ph[0]),
            Text(deviceData.moisture[0]),
          ],
        ),
      ),
    );
  }
}
