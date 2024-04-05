import 'dart:io';

import 'package:datafarm/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class AppSettings extends ChangeNotifier {
  // Singleton logic
  static final AppSettings _shared = AppSettings._internal();
  factory AppSettings() => _shared;
  AppSettings._internal();

  Future<File> getBridgeIdFile() async {
    final filePath = (await getApplicationDocumentsDirectory()).path;
    return File('$filePath/$bridgeIdFile');
  }

  Future<void> setBridgeId(String bridgeId) async {
    final file = await getBridgeIdFile();
    await file.writeAsString(bridgeId);
  }

  Future<String> getBridgeId() async {
    final file = await getBridgeIdFile();
    return await file.readAsString();
  }

  Future<File> getDisplayNameFile() async {
    final filePath = (await getApplicationDocumentsDirectory()).path;
    return File('$filePath/$bridgeIdFile');
  }

  Future<void> setDisplayName(String bridgeId) async {
    final file = await getBridgeIdFile();
    await file.writeAsString(bridgeId);
  }

  Future<String> getDisplayName() async {
    final file = await getDisplayNameFile();
    return await file.readAsString();
  }

  String _host = 'http://45.79.239.100:8000';
  // String _host = 'https://172.17.0.1:8000';

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }
}
