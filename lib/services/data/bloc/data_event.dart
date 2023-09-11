import 'package:flutter/material.dart';

@immutable
abstract class DataEvent {
  const DataEvent();
}

class DataEventInitialise extends DataEvent {
  const DataEventInitialise();
}

class DataEventUser extends DataEvent {
  final String username;
  const DataEventUser({required this.username});
}

class DataEventDevice extends DataEvent {
  final String nodeId;
  const DataEventDevice({required this.nodeId});
}
