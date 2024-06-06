import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class MyDeviceInfoProvider {
  static final MyDeviceInfoProvider _shared = MyDeviceInfoProvider._internal();
  factory MyDeviceInfoProvider() => _shared;
  MyDeviceInfoProvider._internal();

  Future<String?> getId() async {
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
}
