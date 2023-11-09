import 'package:datafarm/services/data/data_provider.dart';
import 'package:datafarm/services/data/data_tmp.dart';

class DFDataProvider implements DataProvider {
  // Singleton logic
  static final DFDataProvider _shared = DFDataProvider._internal();
  factory DFDataProvider() => _shared;
  DFDataProvider._internal();

  @override
  // TODO: implement currentUser
  String? get currentUser => throw UnimplementedError();

  @override
  Future<DeviceData> getDeviceData() {
    // TODO: implement getDeviceData
    throw UnimplementedError();
  }

  @override
  Future<UserDevices> getUserDevices() {
    // TODO: implement getUserDevices
    throw UnimplementedError();
  }

  @override
  Future<void> initialise() {
    // TODO: implement initialise
    throw UnimplementedError();
  }
}
