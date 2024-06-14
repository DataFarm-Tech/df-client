import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:uuid/uuid.dart';

class MyDeviceInfoProvider {
  static final MyDeviceInfoProvider _shared = MyDeviceInfoProvider._internal();
  factory MyDeviceInfoProvider() => _shared;
  MyDeviceInfoProvider._internal();

  Future<String?> getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.id;
    }
    return null;
  }

  String generateApiKey() {
    Uuid uuid = const Uuid();
    return uuid.v4();
  }
}
