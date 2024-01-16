import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:http/http.dart' as http;

class DataService implements DataProvider {
  final DataProvider provider;

  DataService(this.provider);

  @override
  String? get currentUser => provider.currentUser;

  @override
  Future<http.Response> postUser(
      String email, String firstName, String lastName) {
    return provider.postUser(email, firstName, lastName);
  }

  @override
  Future<List<UserDevice>> getUserDevices() {
    return provider.getUserDevices();
  }

  @override
  Future<DeviceData> getDeviceData(String nodeId) {
    return provider.getDeviceData(nodeId);
  }

  @override
  Future<http.Response> postNewNode(String nodeId, String email,
      String nodeName, String coordinates, String paddockName) {
    return provider.postNewNode(
        nodeId, email, nodeName, coordinates, paddockName);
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
  Future<List<String>> getUserPaddocks(String email) {
    return provider.getUserPaddocks(email);
  }

  @override
  Future<http.Response> exportNodeData(String nodeId) {
    return provider.exportNodeData(nodeId);
  }
}
