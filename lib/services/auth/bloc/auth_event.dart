import 'package:flutter/foundation.dart' show immutable;

@immutable
abstract class AuthEvent {
  const AuthEvent();
}

class Initialise extends AuthEvent {
  const Initialise();
}

class LogIn extends AuthEvent {
  final String email;
  final String password;
  const LogIn(this.email, this.password);
}

class LogOut extends AuthEvent {
  const LogOut();
}

class SendEmailVerification extends AuthEvent {
  const SendEmailVerification();
}

class Register extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  const Register(this.email, this.password, this.firstName, this.lastName);
}

class ShouldRegister extends AuthEvent {
  const ShouldRegister();
}

class DisplayData extends AuthEvent {
  final String nodeId;
  const DisplayData(this.nodeId);
}

class UpdateName extends AuthEvent {
  final String displayName;
  const UpdateName(this.displayName);
}
