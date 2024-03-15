import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BTScanner extends StatefulWidget {
  const BTScanner({super.key});

  @override
  State<BTScanner> createState() => _BTScannerState();
}

class _BTScannerState extends State<BTScanner> {
  FlutterBluePlus flutterBlue = FlutterBluePlus();
  List<BluetoothDevice> devices = [];

  @override
  void initState() {
    super.initState();
    scanDevices();
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<void> scanDevices() async {
    await FlutterBluePlus.startScan(androidUsesFineLocation: false);
    FlutterBluePlus.scanResults.listen((results) {
      devices.clear();
      for (ScanResult result in results) {
        var device = result.device;
        if (device.advName.isNotEmpty && devices.every((e) => e.advName != device.advName)) {
          devices.add(device);
        }
      }
      setState(() {});
    });
  }

  Future<void> connectDevice(BluetoothDevice device) async {
    return device.connect();
  }

  void writeCharacteristic(BluetoothDevice device, Guid characteristicId, List<int> data) async {
    List<BluetoothService> services = await device.discoverServices();
    for (BluetoothService service in services) {
      for (BluetoothCharacteristic c in service.characteristics) {
        await c.write(data);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth Scanner'),
      ),
      body: RefreshIndicator(
        onRefresh: scanDevices,
        child: ListView.builder(
          itemCount: devices.length,
          itemBuilder: (context, index) {
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: ListTile(
                title: Text(devices[index].advName),
                subtitle: Text(devices[index].remoteId.toString()),
                onTap: () {
                  connectDevice(devices[index]);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
