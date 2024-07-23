import 'dart:io';

import 'package:datafarm/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class AppSettings extends ChangeNotifier {
  // Singleton logic
  static final AppSettings _shared = AppSettings._internal();
  factory AppSettings() => _shared;
  AppSettings._internal();

  String _host = 'http://45.79.239.100:8001';

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }
}
