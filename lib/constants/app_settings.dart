import 'package:datafarm/constants/theme.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

class AppSettings extends ChangeNotifier {
  // Singleton logic
  static final AppSettings _shared = AppSettings._internal();
  late SharedPreferences session;
  AppSettings._internal();
  factory AppSettings() => _shared;

  // API URI
  String _host = 'http://194.195.255.90:80';

  String get host => _host;

  set host(String newHost) {
    _host = newHost;
    notifyListeners();
  }

  // Auth Persistent Data
  Future<void> initSession() async {
    session = await SharedPreferences.getInstance();
  }

  bool isLoggedIn() {
    return session.getBool('isLoggedIn') ?? false;
  }

  Future<void> setLogIn(bool isLoggedIn) async {
    await session.setBool('isLoggedIn', isLoggedIn);
  }

  String getEmail() {
    return session.getString('email') ?? '';
  }

  Future<void> setEmail(String email) async {
    await session.setString('email', email);
  }

  // Theme Settings
  ThemeData get themeData {
    return isDarkMode() ? myDarkTheme : myLightTheme;
  }

  bool isDarkMode() {
    return session.getBool('isDarkMode') ?? false;
  }

  Future<void> setTheme(bool isDarkMode) async {
    await session.setBool('isDarkMode', isDarkMode);
    notifyListeners();
  }

  // Timezone Settings
  String getTimezone() {
    return session.getString('timezone') ?? tz.local.name;
  }

  Future<void> setTimezone(String timezone) async {
    await session.setString('timezone', timezone);
  }
}
