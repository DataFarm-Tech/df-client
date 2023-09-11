import 'package:flutter/material.dart';

@immutable
abstract class DataState {
  const DataState();
}

class DataStateUninitialised extends DataState {
  const DataStateUninitialised();
}

class DataStateMain extends DataState {
  final String username;
  const DataStateMain({required this.username});
}

class DataStateDevice extends DataState {
  final String nodeId;
  const DataStateDevice({required this.nodeId});
}
