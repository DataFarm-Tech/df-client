import 'package:datafarm/services/data/data_classes.dart';
import 'package:http/http.dart' as http;

abstract class DataProvider {
  Future<DeviceData> getDeviceData(
    String nodeId,
    String level,
    String duration,
  );

  Future<String> postNewNode(
    String nodeId,
    String nodeName,
    String email,
    String controllerId,
  );
  Future<String> postUserController(
    String controllerId,
    String controllerName,
    String email,
  );

  Future<List<Controller>> getUserControllers(String email);

  Future<String> updatePaddock(String paddockId, String paddockName);

  Future<String> deletePaddock(String paddockId);

  Future<List<Node>> getControllerNodes(String paddockId);

  Future<String> updateNodeName(String nodeId, String newNodeName);

  Future<http.Response> deleteNode(String nodeId);

  // Bridges
  Future<List<Bridge>> getUserBridges(String email);

  Future<String> updateBridgeName(String bridgeId, String newBridgeName);

  Future<String> deleteBridge(String bridgeId);
}
