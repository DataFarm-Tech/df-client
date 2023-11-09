import 'package:flutter/material.dart';

class DeviceDataView extends StatelessWidget {
  // final List<dynamic> ph, moisture;
  // const DeviceDataView({super.key, required this.ph, required this.moisture}); //constructor

  final String nodeId;

  const DeviceDataView({super.key, required this.nodeId});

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
        child: Text(nodeId),
      ),
    );
  }
}
