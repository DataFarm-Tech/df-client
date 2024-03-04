import 'package:datafarm/services/data/data_classes.dart';
import 'package:http/http.dart' as http;

abstract class DataProvider {
  String? get currentUser;

  Future<http.Response> postUser(String email);

  Future<List<Node>> getUserNodes();

  Future<DeviceData> getDeviceData(String nodeId);

  Future<http.Response> postNewNode(
    String nodeId,
    String email,
    String nodeName,
    String coordinates,
    String paddockName,
  );

  Future<List<Paddock>> getUserPaddocks(String email);

  Future<List<List<Node>>> getPaddockNodes(List<String> paddockIds);

  Future<http.Response> postNewPaddock(String paddockName, String email);

  Future<http.Response> deleteNode(String nodeId);

  Future<http.Response> exportNodeData(String nodeId);
}
