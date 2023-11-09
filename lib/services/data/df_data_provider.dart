import 'dart:convert';

import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_tmp.dart';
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
    final response = await httpClient.get(Uri.http('$host:$port', '/$endPoint/$nodeId'));

    // if successful
    if (response.statusCode == 200) {
      final deviceData = jsonDecode(response.body) as List<List<dynamic>>;
      return DeviceData(deviceData: deviceData);
    } else {
      throw Exception('Failed to fetch data');
    }
  }

  @override
  Future<UserDevices> getUserDevices() async {
    const userId = defaultUserId;
    final response = await httpClient.get(Uri.http('$host:$port', '/$endPoint/$userId'));

    // if successful
    if (response.statusCode == 200) {
      final receivedData = jsonDecode(response.body) as List<dynamic>;
      return UserDevices(devices: receivedData);
    } else {
      throw Exception('Failed to fetch data');
    }
  }

  @override
  Future<void> initialise() {
    // TODO: implement initialise
    throw UnimplementedError();
  }
}
