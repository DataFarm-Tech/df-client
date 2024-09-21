import 'package:datafarm/services/data/data_classes.dart';
import 'package:http/http.dart' as http;

abstract class DataProvider {
  String? get currentUser;


  Future<http.Response> postUser(User user);

  Future<String> getUserDisplayName(String email);
  Future<String> deleteUser(String email);
  Future<String> updateUserFullName(String currEmail, String newFirstName, String newLastName);

  Future<List<Node>> getUserNodes(String userEmail);

  Future<DeviceData> getDeviceData(String nodeId);

  Future<DeviceData> getDeviceDataByTime(String nodeId, String level, String duration);

  Future<http.Response> postNewNode(
    String nodeId,
    String email,
    String nodeName,
    String coordinates,
    String paddockName,
    String bridgeSerialNumber,
  );

  Future<List<Paddock>> getUserPaddocks(String email);

  Future<List<List<Node>>> getPaddockNodes(List<Paddock> paddocks);

  Future<http.Response> postNewPaddock(String paddockName, String email);

  Future<http.Response> deleteNode(String nodeId);

  Future<http.Response> exportNodeData(String nodeId);

  Future<String> updatePaddock(String paddockId, String paddockName);
  Future<String> updateNodeName(String nodeId, String newNodeName);

  Future<String> deletePaddock(String paddockId);

  Future<String> postApiKey(String deviceId, String apiKey);

  // Bridges
  Future<List<Bridge>> getUserBridges(String email);
  Future<String> updateBridgeName(String bridgeId, String newBridgeName);
  Future<String> deleteBridge(String bridgeId);
}
