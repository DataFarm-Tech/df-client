import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:datafarm/constants/app_constants.dart';
import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

class DFDataProvider implements DataProvider {
  // HTTPS Client
  late final IOClient ioClient;

  // Singleton logic
  static final DFDataProvider _shared = DFDataProvider._internal();
  factory DFDataProvider() => _shared;
  DFDataProvider._internal() {
    final client = HttpClient()
      ..badCertificateCallback = (X509Certificate cert, String host, int port) =>
          true; // Allow all self-signed certificates (INSECURE)
    ioClient = IOClient(client);
  }

  Future<http.Response> makeRequest(String url) async {
    return await ioClient.get(
      Uri.parse(url),
      headers: AppSettings().dfHeaders,
    );
  }

  @override
  Future<DeviceData> getDeviceData(
    String nodeId,
    String soilLevel,
    String startDate,
    String endDate,
  ) async {
    DeviceData deviceData = DeviceData(nodeId, List.empty(), List.empty());

    Map<String, String> level = {"Top Soil": "1", "Middle Soil": "2", "Bottom Soil": "3"};

    try {
      endDate = endDate.replaceFirst('00:00:00', '23:59:59');
      final phResponse = await ioClient
          .post(
            Uri.parse('${AppSettings().host}/$getNodeData'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'node_id': nodeId,
              'type': "ph",
              'level': level[soilLevel]!,
              'start_date': startDate,
              'end_date': endDate,
            }),
          )
          .timeout(timeoutSeconds);
      if (isRequestSuccessful(phResponse.statusCode)) {
        var payload = jsonDecode(phResponse.body) as List<dynamic>;
        deviceData.ph = payload;
      } else {
        throw Exception('Failed to fetch device data');
      }

      final moistResponse = await ioClient
          .post(
            Uri.parse('${AppSettings().host}/$getNodeData'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'node_id': nodeId,
              'type': "moisture",
              'level': level[soilLevel]!,
              'start_date': startDate,
              'end_date': endDate,
            }),
          )
          .timeout(timeoutSeconds);
      if (isRequestSuccessful(moistResponse.statusCode)) {
        var payload = jsonDecode(moistResponse.body) as List<dynamic>;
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
  Future<String> postNewNode(
    String nodeId,
    String nodeName,
    String email,
    String controllerId,
  ) async {
    //perform post request
    try {
      final response = await ioClient
          .post(
            Uri.parse('${AppSettings().host}/$postNewNodeEndPoint'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'node_id': nodeId,
              'name': nodeName,
              'email': email,
              'controller_id': controllerId
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      return response.body;
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<http.Response> deleteNode(String nodeId) async {
    //perform post request
    try {
      final response = await ioClient
          .delete(
            Uri.parse('${AppSettings().host}/$deleteNodeEndPoint?nodeId=$nodeId'),
            headers: AppSettings().dfHeaders,
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      return response;
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> postUserController(
      String controllerId, String controllerName, String email) async {
    //perform post request
    try {
      final response = await ioClient
          .post(
            Uri.parse('${AppSettings().host}/$postNewUserControllerEndPoint'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'controller_id': controllerId,
              'name': controllerName,
              'email': email,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request

      return response.body;
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<List<Controller>> getUserControllers(String email) async {
    try {
      var response =
          await makeRequest('${AppSettings().host}/$getUserControllersEndPoint?email=$email')
              .timeout(timeoutSeconds);
      if (isRequestSuccessful(response.statusCode)) {
        final userData = jsonDecode(response.body);
        List<Controller> userPaddocks = List.empty(growable: true);

        for (var paddock in userData) {
          userPaddocks.add(Controller.fromJSON(paddock));
        }

        return userPaddocks;
      } else {
        throw Exception('${response.statusCode} Failed to fetch user devices');
      }
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<UserNotification>> getUserNotifications(String email) async {
    try {
      var response =
          await makeRequest('${AppSettings().host}/$getUserNotificationsEndPoint?email=$email')
              .timeout(timeoutSeconds);
      if (isRequestSuccessful(response.statusCode)) {
        List<UserNotification> userNotifications = List.empty(growable: true);
        print(response.body);
        for (var notification in jsonDecode(response.body)) {
          userNotifications.add(UserNotification.fromJson(notification));
        }

        return userNotifications;
      } else {
        throw Exception('${response.statusCode} Failed to fetch user notifications');
      }
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Node>> getControllerNodes(String controllerId) async {
    try {
      List<Node> nodes = List.empty(growable: true);

      var response = await makeRequest(
        '${AppSettings().host}/$getControllerNodesEndPoint?controller_id=$controllerId',
      );
      if (isRequestSuccessful(response.statusCode)) {
        final nodesJson = jsonDecode(response.body);

        for (var nodeJson in nodesJson) {
          nodes.add(Node.fromJSON(nodeJson));
        }
      } else {
        throw Exception('Failed to fetch user devices');
      }

      return nodes;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<double>> getControllerDashboard(String controllerId) async {
    try {
      var response = await makeRequest(
        '${AppSettings().host}/$getControllerDashboardEndPoint?controller_id=$controllerId',
      );
      if (isRequestSuccessful(response.statusCode)) {
        List<dynamic> responseValues = jsonDecode(response.body);
        List<double> dashboardValues =
            responseValues.map((e) => double.parse(e.toString())).toList();
        return dashboardValues;
      } else {
        final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
        throw Exception(responseJson['detail']);
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String> updatePaddock(String paddockId, String paddockName) async {
    try {
      final response = await ioClient
          .put(
            Uri.parse('${AppSettings().host}/$updatePaddockEndPoint'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'paddockId': paddockId,
              'newName': paddockName,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        return "Paddock update success";
      }
      return "Paddock update failure";
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> updateNodeName(String nodeId, String newNodeName) async {
    try {
      final response = await ioClient
          .put(
            Uri.parse('${AppSettings().host}/$updateNodeNameEndPoint'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'node_id': nodeId,
              'name': newNodeName,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        if (response.body.contains('Duplicate entry')) {
          return 'This entry already exists';
        }
        return jsonDecode(response.body);
      }
      return "Node name update failure";
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> deletePaddock(String paddockId) async {
    try {
      final response = await ioClient
          .delete(
            Uri.parse('${AppSettings().host}/$deletePaddockEndPoint/$paddockId'),
            headers: AppSettings().dfHeaders,
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return "Paddock delete failure";
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }
}
