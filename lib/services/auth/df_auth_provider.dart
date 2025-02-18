import 'dart:async';
import 'dart:convert';

import 'package:datafarm/constants/app_constants.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/services/auth/auth_provider.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:http/http.dart' as http;

class DFAuthProvider implements AuthProvider {
  static final DFAuthProvider _shared = DFAuthProvider._internal();
  factory DFAuthProvider() => _shared;
  DFAuthProvider._internal();

  @override
  Future<bool> createUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppSettings().host}/$createUserEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'email': email,
              'password': password,
              'first_name': firstName,
              'last_name': lastName,
            }),
          )
          .timeout(timeoutSeconds);
      return isRequestSuccessful(response.statusCode);
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> initialise() async {
    await AppSettings().initSession();
  }

  @override
  Future<bool> logIn({required String email, required String password}) async {
    try {
      final response = await http
          .post(
            Uri.parse('${AppSettings().host}/$loginUserEndPoint'),
            headers: <String, String>{
              'X-API-Key': apiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(<String, String>{
              'email': email,
              'password': password,
            }),
          )
          .timeout(timeoutSeconds);

      if (isRequestSuccessful(response.statusCode)) {
        await AppSettings().setEmail(email);
        await AppSettings().setLogIn(true);
      }

      return AppSettings().isLoggedIn();
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logOut() async {
    await AppSettings().setEmail('');
    await AppSettings().setLogIn(false);
  }

  @override
  Future<void> sendEmailVerification() {
    // TODO: implement sendEmailVerification
    throw UnimplementedError();
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    // TODO: implement sendPasswordReset
    throw UnimplementedError();
  }
}
