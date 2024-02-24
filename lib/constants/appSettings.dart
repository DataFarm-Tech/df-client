import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  String _host = 'https://c3d5-61-69-155-145.ngrok-free.app';

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }
}
