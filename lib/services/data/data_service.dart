import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:http/http.dart' as http;

class DataService implements DataProvider {
  final DataProvider provider;

  DataService(this.provider);

  @override
  String? get currentUser => provider.currentUser;

  @override
  Future<http.Response> postUser(User user) {
    return provider.postUser(user);
  }

  @override
  Future<List<Node>> getUserNodes(String userEmail) {
    return provider.getUserNodes(userEmail);
  }

  @override
  Future<DeviceData> getDeviceData(String nodeId) {
    return provider.getDeviceData(nodeId);
  }

  @override
  Future<DeviceData> getDeviceDataByTime(
      String nodeId, String level, String duration) {
    return provider.getDeviceDataByTime(nodeId, level, duration);
  }

  @override
  Future<http.Response> postNewNode(
    String nodeId,
    String email,
    String nodeName,
    String coordinates,
    String paddockName,
    String bridgeSerialNumber,
  ) {
    return provider.postNewNode(
      nodeId,
      email,
      nodeName,
      coordinates,
      paddockName,
      bridgeSerialNumber,
    );
  }

  @override
  Future<http.Response> postNewPaddock(String paddockName, String email) {
    return provider.postNewPaddock(paddockName, email);
  }

  @override
  Future<http.Response> deleteNode(String nodeId) {
    return provider.deleteNode(nodeId);
  }

  @override
  Future<List<Paddock>> getUserPaddocks(String email) {
    return provider.getUserPaddocks(email);
  }

  @override
  Future<http.Response> exportNodeData(String nodeId) {
    return provider.exportNodeData(nodeId);
  }

  @override
  Future<List<List<Node>>> getPaddockNodes(List<Paddock> paddocks) {
    return provider.getPaddockNodes(paddocks);
  }

  @override
  Future<String> updatePaddock(String paddockId, String paddockName) {
    return provider.updatePaddock(paddockId, paddockName);
  }

  @override
  Future<String> updateNodeName(String nodeId, String newNodeName) {
    return provider.updatePaddock(nodeId, newNodeName);
  }

  @override
  Future<String> deletePaddock(String paddockId) {
    return provider.deletePaddock(paddockId);
  }

  @override
  Future<String> postApiKey(String deviceId, String apiKey) {
    return provider.postApiKey(deviceId, apiKey);
  }

  @override
  Future<List<Bridge>> getUserBridges(String email) {
    return provider.getUserBridges(email);
  }

  @override
  Future<String> updateBridgeName(String bridgeId, String newBridgeName) {
    return provider.updateBridgeName(bridgeId, newBridgeName);
  }

  @override
  Future<String> deleteBridge(String bridgeId) {
    return provider.deleteBridge(bridgeId);
  }

  @override
  Future<String> getUserDisplayName(String email) {
    return provider.getUserDisplayName(email);
  }

  @override
  Future<String> deleteUser(String email) {
    return provider.deleteUser(email);
  }

  @override
  Future<String> updateUserFullName(
      String currEmail, String newFirstName, String newLastName) {
    return provider.updateUserFullName(currEmail, newFirstName, newLastName);
  }
}
