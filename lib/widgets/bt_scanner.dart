import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BTScanner extends StatefulWidget {
  const BTScanner({super.key});

  @override
  State<BTScanner> createState() => _BTScannerState();
}

class _BTScannerState extends State<BTScanner> {
  FlutterBluePlus flutterBlue = FlutterBluePlus();
  final String serviceUuid = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  final String characteristicUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
  final String targetDeviceName = "DataFarm";
  late StreamSubscription<ScanResult> scanSubscription;
  late BluetoothDevice targetDevice;
  late BluetoothCharacteristic targetCharacteristic;
  String connectionStatus = "";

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
    setState(() {
      connectionStatus = 'Scanning';
    });

    await FlutterBluePlus.startScan(androidUsesFineLocation: false);
    FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult result in results) {
        if (result.device.advName.contains(targetDeviceName)) {
          setState(() {
            connectionStatus = "Found Target Device";
          });
          targetDevice = result.device;
          connectDevice(targetDevice);
        }
      }
    });
  }

  Future<void> connectDevice(BluetoothDevice device) async {
    setState(() {
      connectionStatus = "Device Connecting";
    });
    await device.connect();
    setState(() {
      connectionStatus = "Device Connected";
    });

    discoverServices();
  }

  Future<void> disconnectDevice() async {
    targetDevice.disconnect();

    setState(() {
      connectionStatus = "Device Disconnected";
    });
  }

  Future<void> discoverServices() async {
    List<BluetoothService> services = await targetDevice.discoverServices();
    for (var service in services) {
      if (service.uuid.toString() == serviceUuid) {
        for (var characteristics in service.characteristics) {
          if (characteristics.uuid.toString() == characteristicUuid) {
            targetCharacteristic = characteristics;
            setState(() {
              connectionStatus = "${targetDevice.advName} Ready";
            });
          }
        }
      }
    }
  }

  Future<void> writeData() async {
    String data = '${ssidController.text},${passwordController.text}';
    await sendToBridge(data);
  }

  Future<void> sendToBridge(String data) async {
    List<int> bytes = utf8.encode(data);
    await targetCharacteristic.write(bytes);
  }

  TextEditingController ssidController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(connectionStatus),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: ssidController,
              decoration: const InputDecoration(labelText: 'Wifi SSID'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Wifi Password'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: writeData,
              child: const Text('Send to Bridge'),
            ),
          )
        ],
      ),
    );
  }
}
