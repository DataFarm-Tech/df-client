import 'package:datafarm/services/data/data_classes.dart';
import 'package:http/http.dart' as http;

abstract class DataProvider {
  Future<DeviceData> getDeviceData(
    String nodeId,
    String level,
    String startDate,
    String endDate,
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

  Future<List<UserNotification>> getUserNotifications(String email);

  Future<String> updatePaddock(String paddockId, String paddockName);

  Future<String> deletePaddock(String paddockId);

  Future<List<Node>> getControllerNodes(String paddockId);

  Future<List<double>> getControllerDashboard(String controllerId);

  Future<String> updateNodeName(String nodeId, String newNodeName);

  Future<http.Response> deleteNode(String nodeId);
}
