import 'dart:convert';

import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/constants/api_constants.dart';
import 'package:http/http.dart' as http;

class DFDataProvider implements DataProvider {
  // Singleton logic
  static final DFDataProvider _shared = DFDataProvider._internal();
  factory DFDataProvider() => _shared;
  DFDataProvider._internal();

  // member vars
  final httpClient = http.Client();

  @override
  String? get currentUser => FirebaseAuthProvider().currentUser?.email;

  @override
  Future<DeviceData> getDeviceData(String nodeId) async {
    DeviceData? deviceData;

    try {
      var response = await httpClient.get(Uri.http('$host:$port', '/$getPHEndPoint/$nodeId'));
      if (response.statusCode == 200) {
        deviceData?.ph = jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Failed to fetch data');
      }

      response = await httpClient.get(Uri.http('$host:$port', '/$getMoistureEndPoint/$nodeId'));
      if (response.statusCode == 200) {
        deviceData?.moisture = jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Failed to fetch data');
      }
    } catch (e) {
      rethrow;
    }

    return deviceData!;
  }

  @override
  Future<UserDevices> getUserDevices() async {
    const userId = defaultUserId;

    try {
      var response = await httpClient.get(Uri.http('$host:$port', '/$getUserDataEndPoint/$userId'));
      if (response.statusCode == 200) {
        final receivedData = jsonDecode(response.body) as List<dynamic>;
        return UserDevices(devices: receivedData);
      } else {
        throw Exception('Failed to fetch data');
      }
    } catch (e) {
      rethrow;
    }
  }
}
