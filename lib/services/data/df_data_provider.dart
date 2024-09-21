import 'dart:async';
import 'dart:convert';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/constants/app_constants.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:intl/intl.dart';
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
      var response =
          await makeRequest('${AppSettings().host}/$getPHEndPoint/$nodeId');
      if (response.statusCode == 200) {
        var payload = jsonDecode(response.body) as List<dynamic>;
        deviceData.ph = payload;
      } else {
        throw Exception('Failed to fetch device data');
      }

      response = await makeRequest(
          '${AppSettings().host}/$getMoistureEndPoint/$nodeId');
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
  Future<DeviceData> getDeviceDataByTime(
      String nodeId, String level, String duration) async {
    DeviceData deviceData = DeviceData(nodeId, List.empty(), List.empty());
    String currentDate = DateFormat(dateTimeFormat).format(DateTime.now());

    String startDate;
    if (level == "Top Soil") {
      level = '1';
    } else if (level == "Middle Soil") {
      level = '2';
    } else if (level == "Bottom Soil") {
      level = '3';
    }

    if (duration == "Past Day") {
      // If Past Day, set start date to yesterday
      startDate = DateFormat(dateTimeFormat)
          .format(DateTime.now().subtract(const Duration(days: 1)));
    } else if (duration == "Past Week") {
      // If Past Week, set start date to a week ago
      startDate = DateFormat(dateTimeFormat)
          .format(DateTime.now().subtract(const Duration(days: 7)));
    } else if (duration == "Past Month") {
      // If Past Month, set start date to a month ago
      startDate = DateFormat(dateTimeFormat)
          .format(DateTime.now().subtract(const Duration(days: 30)));
    } else if (duration == "Past Year") {
      // If Past Year, set start date to a year ago
      startDate = DateFormat(dateTimeFormat)
          .format(DateTime.now().subtract(const Duration(days: 365)));
    } else {
      // Handle unknown duration (optional)
      throw ArgumentError('Unknown duration: $duration');
    }

    try {
      print(jsonEncode(<String, String>{
        'nodeId': nodeId,
        'type': "ph",
        'level': level,
        'startDate': startDate,
        'endDate': currentDate,
      }));
      final phResponse = await http
          .post(
            Uri.parse('${AppSettings().host}/$getDataByTime'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'nodeId': nodeId,
              'type': "ph",
              'level': level,
              'startDate': startDate,
              'endDate': currentDate,
            }),
          )
          .timeout(timeoutSeconds);
      if (phResponse.statusCode == 200 || phResponse.statusCode == 201) {
        var payload = jsonDecode(phResponse.body) as List<dynamic>;
        deviceData.ph = payload;
      } else {
        throw Exception('Failed to fetch device data');
      }

      final moistResponse = await http
          .post(
            Uri.parse('${AppSettings().host}/$getDataByTime'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'nodeId': nodeId,
              'type': "moisture",
              'level': level,
              'startDate': startDate,
              'endDate': currentDate,
            }),
          )
          .timeout(timeoutSeconds);
      if (moistResponse.statusCode == 200 || moistResponse.statusCode == 201) {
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
  Future<List<Node>> getUserNodes(String userEmail) async {
    try {
      var response = await makeRequest(
          '${AppSettings().host}/$getUserNodesEndPoint/$userEmail');
      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body) as List<dynamic>;
        List<Node> userDevices = List.empty(growable: true);

        for (var userDevice in userData) {
          userDevices.add(Node.fromResponse(userDevice));
        }
        return userDevices;
      } else {
        throw Exception('Failed to fetch user devices');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  // Future<http.Response> postNewNode(String nodeId, String email) async {
  //   return http.post(Uri.parse('${AppSettings().host}:$port/$postNewNodeEndPoint/'),
  //       headers: <String, String>{
  //         'X-API-Key': apiKey,
  //         'Content-Type': 'application/json',
  //       },
  //       body: jsonEncode(<String, String>{
  //         'nodeId': nodeId,
  //         'email': email,
  //       }));
  // }
  Future<http.Response> postNewNode(
    String nodeId,
    String email,
    String nodeName,
    String coordinates,
    String paddockId,
    String bridgeSerialNumber,
  ) async {
    //perform post request
    try {
      final response = await http
          .post(
            Uri.parse('${AppSettings().host}/$postNewNodeEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'nodeId': nodeId,
              'name': nodeName,
              'userEmail': email,
              'paddockId': paddockId,
              'gps': coordinates,
              'bridgeId': bridgeSerialNumber,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      return response;
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<http.Response> deleteNode(String nodeId) async {
    //perform post request
    try {
      final response = await http.delete(
        Uri.parse('${AppSettings().host}/$deleteNodeEndPoint/$nodeId'),
        headers: <String, String>{
          'X-API-Key': apiKey,
        },
      ).timeout(timeoutSeconds); // Timeout for the entire request
      return response;
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<http.Response> postNewPaddock(String paddockName, String email) async {
    //perform post request
    try {
      final response = await http
          .post(
            Uri.parse('${AppSettings().host}/$postNewPaddockEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'paddockName': paddockName,
              'userEmail': email,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      return response;
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<http.Response> postUser(User user) async {
    //perform post request
    try {
      final response = await http
          .post(
            Uri.parse('${AppSettings().host}/$postNewUserEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'email': user.email,
              'firstName': user.firstName,
              'lastName': user.lastname,
              'password': user.password,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      return response;
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> getUserDisplayName(String email) async {
    String displayName = 'DataFarm User';
    try {
      var response = await makeRequest(
          '${AppSettings().host}/$getUserDisplayNameEndPoint/?email=$email');
      if (successfulRequest(response.statusCode)) {
        var names = jsonDecode(response.body) as List<dynamic>;
        displayName = '${names[0][0]} ${names[0][1]}';
      } else {
        throw Exception('Failed to display name');
      }
    } catch (e) {
      rethrow;
    }

    return displayName;
  }

  @override
  Future<http.Response> exportNodeData(String nodeId) async {
    //perform post request
    try {
      final response = await http.get(
        Uri.parse('${AppSettings().host}/$exportNodeDataEndPoint/$nodeId'),
        headers: <String, String>{
          'X-API-Key': apiKey,
          'Content-Type': 'application/json',
        },
      ).timeout(timeoutSeconds); // Timeout for the entire request
      return response;
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<List<Paddock>> getUserPaddocks(String email) async {
    try {
      var response = await makeRequest(
              '${AppSettings().host}/$getUserPaddocksEndPoint?email=$email')
          .timeout(timeoutSeconds);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final userData = jsonDecode(response.body) as List<dynamic>;
        List<Paddock> userPaddocks = List.empty(growable: true);

        for (var userPaddock in userData) {
          userPaddocks.add(Paddock.fromResponse(userPaddock));
        }
        return userPaddocks;
      } else {
        throw Exception('${response.statusCode} Failed to fetch user devices');
      }
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<List<Node>>> getPaddockNodes(List<Paddock> paddocks) async {
    try {
      List<List<Node>> allNodes = List.empty(growable: true);

      for (Paddock paddock in paddocks) {
        var response = await makeRequest(
          '${AppSettings().host}/$getPaddockNodesEndPoint?paddockId=${paddock.paddockId}',
        );
        if (response.statusCode == 200 || response.statusCode == 201) {
          final paddockNodesData = jsonDecode(response.body) as List<dynamic>;
          List<Node> paddockNodes = List.empty(growable: true);

          for (var paddockNodeData in paddockNodesData) {
            paddockNodes.add(Node.fromResponse(paddockNodeData));
          }

          allNodes.add(paddockNodes);
        } else {
          throw Exception('Failed to fetch user devices');
        }
      }

      return allNodes;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String> updatePaddock(String paddockId, String paddockName) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppSettings().host}/$updatePaddockEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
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
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> updateNodeName(String nodeId, String newNodeName) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppSettings().host}/$updateNodeNameEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'nodeId': nodeId,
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
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> deletePaddock(String paddockId) async {
    try {
      final response = await http.delete(
        Uri.parse('${AppSettings().host}/$deletePaddockEndPoint/$paddockId'),
        headers: <String, String>{
          'X-API-Key': apiKey,
        },
      ).timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return "Paddock delete failure";
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> postApiKey(String deviceId, String apiKey) async {
    return "success";
  }

  @override
  Future<List<Bridge>> getUserBridges(String email) async {
    const int maxRetries = 3;
    int retryCount = 0;
    int delaySeconds = 2;

    while (retryCount < maxRetries) {
      try {
        var response = await makeRequest(
          '${AppSettings().host}/$getUserBridgesEndPoint?userEmail=$email',
        );
        if (response.statusCode == 200 || response.statusCode == 201) {
          final List<dynamic> responseJson = jsonDecode(response.body);
          if (responseJson.every((item) => item is List && item.length == 3)) {
            List<Bridge> bridges = responseJson.map((item) {
              return Bridge(
                bridgeId: item[0], // First item is the bridgeId
                bridgeName: item[1], // Second item is the bridgeName
                nodes: [], // Default empty node list for now
              );
            }).toList();

            return bridges;
          } else {
            throw Exception(
                'Unexpected response format: Expected a list of lists with two elements each');
          }
        } else if (response.statusCode == 429) {
          // Handle rate limit exceeded error
          await Future.delayed(Duration(seconds: delaySeconds));
          delaySeconds *= 2;
          retryCount++;
        } else {
          throw Exception('Failed to fetch user\'s bridges');
        }
      } catch (e) {
        if (retryCount >= maxRetries) {
          throw Exception(
              'Failed to fetch user\'s bridges after $maxRetries attempts');
        }
        retryCount++;
        await Future.delayed(
            Duration(seconds: delaySeconds)); // Wait before retrying
        delaySeconds *= 2;
      }
    }
    // If all retries fail, throw an exception
    throw Exception(
        'Failed to fetch user\'s bridges after $maxRetries attempts');
  }

  @override
  Future<String> updateBridgeName(String bridgeId, String newBridgeName) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppSettings().host}/$updateBridgeEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'bridgeId': bridgeId,
              'userEmail': currentUser ?? '', // Use the current user's email
              'name': newBridgeName,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        if (response.body.contains('Duplicate entry')) {
          return 'This entry already exists';
        }
        return jsonDecode(response.body);
      }
      return "Bridge name update failure";
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      return "An error occurred: $e";
    }
  }

  @override
  Future<String> deleteBridge(String bridgeId) async {
    try {
      final response = await http.delete(
        Uri.parse(
            '${AppSettings().host}/$deleteBridgeEndPoint?bridgeId=$bridgeId'),
        headers: <String, String>{
          'X-API-Key': apiKey,
        },
      ).timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          final decodedBody = jsonDecode(response.body);
          if (decodedBody != null && decodedBody is String) {
            return decodedBody;
          }
        }
        return "Bridge deleted successfully"; // Default success message if response body is null or empty
      }
      return "Bridge delete failure";
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> deleteUser(String email) async {
    try {
      final response = await http.delete(
        Uri.parse('${AppSettings().host}/$deleteUserEndPoint/$email'),
        headers: <String, String>{
          'X-API-Key': apiKey,
        },
      ).timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        if (response.body.isNotEmpty) {
          final decodedBody = jsonDecode(response.body);
          if (decodedBody != null && decodedBody is String) {
            return decodedBody;
          }
        }
        return "User's account deleted successfully"; // Default success message if response body is null or empty
      }
      return "User's account delete failure";
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> updateUserFullName(
      String currEmail, String newFirstName, String newLastName) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppSettings().host}/$updateUserFullNameEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'currEmail': currEmail,
              'newFirstName': newFirstName,
              'newLastName': newLastName,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        if (response.body.contains('Duplicate entry')) {
          return 'This entry already exists';
        }
        return jsonDecode(response.body) ??
            'Success'; // Return 'Success' instead of null
      }
      return "User's fullname update failure";
    } on TimeoutException catch (_) {
      throw TimeoutException(
          'Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      return "An error occurred: $e";
    }
  }
}
