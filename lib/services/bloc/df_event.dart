import 'package:flutter/foundation.dart' show immutable;

@immutable
abstract class Event {
  const Event();
}

class Initialise extends Event {
  const Initialise();
}

class LogIn extends Event {
  final String email;
  final String password;
  const LogIn(this.email, this.password);
}

class LogOut extends Event {
  const LogOut();
}

class SendEmailVerification extends Event {
  const SendEmailVerification();
}

class Register extends Event {
  final String email;
  final String password;
  const Register(this.email, this.password);
}

class ShouldRegister extends Event {
  const ShouldRegister();
}

class GetDeviceData extends Event {
  final String nodeId;
  const GetDeviceData({required this.nodeId});
}

// class DataEventGetUser extends DataEvent {}

// class DataEventGetDevice extends DataEvent {}
