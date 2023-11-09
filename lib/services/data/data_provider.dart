import 'package:datafarm/services/data/data_tmp.dart';

abstract class DataProvider {
  Future<void> initialise();

  String? get currentUser;

  Future<UserDevices> getUserDevices();

  Future<DeviceData> getDeviceData(String nodeId);
}
