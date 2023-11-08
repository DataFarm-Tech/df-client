import 'package:flutter/foundation.dart' show immutable;

@immutable
abstract class DFEvent {
  const DFEvent();
}

class Initialise extends DFEvent {
  const Initialise();
}

class LogIn extends DFEvent {
  final String email;
  final String password;
  const LogIn(this.email, this.password);
}

class LogOut extends DFEvent {
  const LogOut();
}

class SendEmailVerification extends DFEvent {
  const SendEmailVerification();
}

class Register extends DFEvent {
  final String email;
  final String password;
  const Register(this.email, this.password);
}

class ShouldRegister extends DFEvent {
  const ShouldRegister();
}

class GetUserDevices extends DFEvent {
  final String userId;
  const GetUserDevices({required this.userId});
}

class GetDeviceData extends DFEvent {
  final String nodeId;
  const GetDeviceData({required this.nodeId});
}
