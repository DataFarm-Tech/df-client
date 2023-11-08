import 'package:flutter/material.dart';

class DeviceDataView extends StatelessWidget {
  // final List<dynamic> nodes; //data type that can be changed to other data type
  // const DeviceView({super.key, required this.nodes}); //constructor
  const DeviceDataView({super.key}); //constructor

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device XYZ')),
      body: const Center(
        child: Text("Hello"),
      ),
    );
  }
}
