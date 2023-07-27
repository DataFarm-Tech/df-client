import 'package:flutter/material.dart';

class DeviceView extends StatelessWidget {
  const DeviceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device XYZ')),
      body: const Center(
        child: Text('Device stats here'),
      ),
    );
  }
}
