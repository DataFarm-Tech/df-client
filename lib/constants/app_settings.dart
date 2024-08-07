import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  // Singleton logic
  static final AppSettings _shared = AppSettings._internal();
  factory AppSettings() => _shared;
  AppSettings._internal();

  // String _host = 'http://45.79.239.100:8001';
  String _host = 'http://194.195.255.90:80';

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }
}
