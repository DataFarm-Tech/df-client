import 'package:flutter/material.dart';

const defaultBridgeId = 'bsn123';

class AppSettings extends ChangeNotifier {
  String _host = 'http://45.79.239.100:8000';
  // String _host = 'https://172.17.0.1:8000';

  String bridgeId = defaultBridgeId;

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }
}
