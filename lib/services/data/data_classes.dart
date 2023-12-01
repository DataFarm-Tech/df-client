class UserDevice {
  final String nodeId;
  final String nodeName;
  final String paddock;
  const UserDevice({required this.nodeId, required this.nodeName, required this.paddock});

  factory UserDevice.fromResponse(List<dynamic> output) {
    return UserDevice(
      nodeId: output[0],
      nodeName: output[1],
      paddock: output[2],
    );
  }
}

class DeviceData {
  String nodeId;
  List<dynamic> ph;
  List<dynamic> moisture;

  DeviceData(this.nodeId, this.ph, this.moisture);
}
