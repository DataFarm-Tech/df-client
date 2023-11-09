import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_tmp.dart';

class DataService implements DataProvider {
  final DataProvider provider;

  DataService(this.provider);

  @override
  String? get currentUser => provider.currentUser;

  @override
  Future<void> initialise() {
    return provider.initialise();
  }

  @override
  Future<UserDevices> getUserDevices() {
    return provider.getUserDevices();
  }

  @override
  Future<DeviceData> getDeviceData(String nodeId) {
    return provider.getDeviceData(nodeId);
  }
}
