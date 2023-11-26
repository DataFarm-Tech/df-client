class UserDevice {
  final String nodeId;
  final String nodeName;
  final String paddock;
  const UserDevice({required this.nodeId, required this.nodeName, required this.paddock});
}

class DeviceData {
  String nodeId;
  List<dynamic> ph;
  List<dynamic> moisture;

  DeviceData(this.nodeId, this.ph, this.moisture);
}
