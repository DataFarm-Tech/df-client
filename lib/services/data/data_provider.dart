import 'package:datafarm/services/data/data_classes.dart';

abstract class DataProvider {
  String? get currentUser;

  Future<List<UserDevice>> getUserDevices();

  Future<DeviceData> getDeviceData(String nodeId);
}
