import 'dart:convert';

import 'package:datafarm/constants/api_constants.dart';
import 'package:http/http.dart' as http;

class UserDevices {
  // final List<Device> devices;
  final List<dynamic> devices;
  const UserDevices({required this.devices});
}

class DeviceData {
  final List<List<dynamic>> deviceData;
  const DeviceData({required this.deviceData});
}

Future<UserDevices> getUserDevices(String userId) async {
  userId = defaultUserId;

  final http.Client client = http.Client();

  final response = await client.get(Uri.http('$host:$port', '/$endPoint/$userId'));

  // if successful
  if (response.statusCode == 200) {
    final receivedData = jsonDecode(response.body) as List<dynamic>;
    return UserDevices(devices: receivedData);
  } else {
    throw Exception('Failed to fetch data');
  }
}

Future<DeviceData> getDeviceData(String nodeId) async {
  nodeId = defaultNodeId;

  final http.Client client = http.Client();

  final response = await client.get(Uri.http('$host:$port', '/$endPoint/$nodeId'));

  // if successful
  if (response.statusCode == 200) {
    final deviceData = jsonDecode(response.body) as List<List<dynamic>>;
    return DeviceData(deviceData: deviceData);
  } else {
    throw Exception('Failed to fetch data');
  }
}
