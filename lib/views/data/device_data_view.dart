import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:flutter/material.dart';

class DeviceDataView extends StatelessWidget {
  // final DeviceData deviceData;
  final String nodeId;

  const DeviceDataView({super.key, required this.nodeId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DeviceData>(
      future: DFDataProvider().getDeviceData(nodeId),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final deviceData = snapshot.data!;
          return Scaffold(
            appBar: AppBar(title: const Text('Device XYZ')),
            body: Center(
              child: Column(
                children: [
                  Text(deviceData.ph.toString()),
                  Text(deviceData.moisture.toString()),
                ],
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Text('${snapshot.error}');
        } else {
          return const CircularProgressIndicator();
        }
      },
    );
  }
}
