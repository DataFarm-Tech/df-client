import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  String _host = 'http://10.0.2.2:8000';

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }
}
