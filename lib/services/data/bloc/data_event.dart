import 'package:flutter/material.dart';

@immutable
abstract class DataEvent {}

class DataEventUser extends DataEvent {
  final String username;
  DataEventUser({required this.username});
}

class DataEventDevice extends DataEvent {
  final String nodeId;
  DataEventDevice({required this.nodeId});
}
