import 'package:flutter/material.dart';

@immutable
abstract class DataState {}

class DataStateMain extends DataState {
  final String username;
  DataStateMain({required this.username});
}

class DataStateDevice extends DataState {
  final String nodeId;
  DataStateDevice({required this.nodeId});
}
