import 'dart:convert';

import 'package:datafarm/helpers/funcs.dart';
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

  Future<http.Response> makeRequest(String url) async {
    return await http.get(
      Uri.parse(url),
      headers: {'X-API-Key': apiKey},
    );
  }

  @override
  String? get currentUser => FirebaseAuthProvider().currentUser?.email;

  @override
  Future<DeviceData> getDeviceData(String nodeId) async {
    DeviceData deviceData = DeviceData(nodeId, List.empty(), List.empty());

    try {
      var response = await makeRequest('$host:$port/$getPHEndPoint/$nodeId');
      if (response.statusCode == 200) {
        var payload = jsonDecode(response.body) as List<dynamic>;
        deviceData.ph = payload;
      } else {
        throw Exception('Failed to fetch device data');
      }

      response = await makeRequest('$host:$port/$getMoistureEndPoint/$nodeId');
      if (response.statusCode == 200) {
        var payload = jsonDecode(response.body) as List<dynamic>;
        deviceData.moisture = payload;
      } else {
        throw Exception('Failed to fetch device data');
      }
    } catch (e) {
      rethrow;
    }

    return deviceData;
  }

  @override
  Future<List<UserDevice>> getUserDevices() async {
    const userId = defaultUserId;

    try {
      var response = await makeRequest('$host:$port/$getUserDataEndPoint/$userId');
      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body) as List<dynamic>;
        List<UserDevice> userDevices = List.empty(growable: true);

        for (var userDevice in userData) {
          userDevices.add(
            UserDevice(
              nodeId: userDevice[0],
              nodeName: userDevice[1],
              paddock: userDevice[2],
            ),
          );
        }
        return userDevices;
        // return processUserData(userDevices);
      } else {
        throw Exception('Failed to fetch user devices');
      }
    } catch (e) {
      rethrow;
    }
  }
}
