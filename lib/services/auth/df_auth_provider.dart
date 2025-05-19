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
  Future<void> initialise() async {}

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
            headers: AppSettings().dfHeaders,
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
  Future<bool> deleteUser(String email) async {
    try {
      final response = await http
          .delete(
            Uri.parse('${AppSettings().host}/$deleteUserEndPoint/?email=$email'),
            headers: AppSettings().dfHeaders,
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      return (response.statusCode == 200) ? true : false;
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      rethrow; // Rethrow the exception for further handling or logging
    }
  }

  @override
  Future<String> getUserDisplayName(String email) async {
    String displayName = 'DataFarm User';
    try {
      var response = await http.get(
        Uri.parse('${AppSettings().host}/$getUserDisplayNameEndPoint/?email=$email'),
        headers: AppSettings().dfHeaders,
      );
      if (isRequestSuccessful(response.statusCode)) {
        var names = jsonDecode(response.body) as Map<String, dynamic>;
        displayName = '${names['first_name']} ${names['last_name']}';
      } else {
        throw Exception('Failed to display name');
      }
    } catch (e) {
      rethrow;
    }

    return displayName;
  }

  @override
  Future<String> updateUserDetails(
      String currEmail, String newFirstName, String newLastName) async {
    try {
      final response = await http
          .put(
            Uri.parse('${AppSettings().host}/$updateUserFullNameEndPoint'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'currEmail': currEmail,
              'newFirstName': newFirstName,
              'newLastName': newLastName,
            }),
          )
          .timeout(timeoutSeconds); // Timeout for the entire request
      if (response.statusCode == 200) {
        if (response.body.contains('Duplicate entry')) {
          return 'This entry already exists';
        }
        return jsonDecode(response.body) ?? 'Success'; // Return 'Success' instead of null
      }
      return "User's fullname update failure";
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out'); // Throw or handle the timeout as needed
    } catch (e) {
      return "An error occurred: $e";
    }
  }

  @override
  Future<bool> logIn({required String email, required String password}) async {
    print('trying to login)');
    try {
      final response = await http
          .post(
            Uri.parse('${AppSettings().host}/$loginUserEndPoint'),
            headers: AppSettings().dfHeaders,
            body: jsonEncode(<String, String>{
              'email': email,
              'password': password,
            }),
          )
          .timeout(timeoutSeconds);
      print('request made');

      if (isRequestSuccessful(response.statusCode)) {
        await AppSettings().setEmail(email);
        await AppSettings().setLogIn(true);
        final responseContent = jsonDecode(response.body) as Map<String, dynamic>;
        final apiKey = responseContent['access_token'];
        await AppSettings().setApiKey(apiKey);
      } else {
        print('login unsuccessful');
      }

      return AppSettings().isLoggedIn();
    } on TimeoutException catch (_) {
      throw TimeoutException('Request timed out');
    } catch (e) {
      print(e.toString());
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
