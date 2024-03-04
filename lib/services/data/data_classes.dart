class UserDevice {
  final String nodeId;
  final String nodeName;
  final String paddock;
  const UserDevice({required this.nodeId, required this.nodeName, required this.paddock});

  factory UserDevice.fromResponse(List<dynamic> response) {
    return UserDevice(
      nodeId: response[0],
      nodeName: response[1],
      paddock: response[2],
    );
  }
}

class UserPaddock {
  final String paddockId;
  final String paddockName;

  UserPaddock({required this.paddockId, required this.paddockName});

  factory UserPaddock.fromResponse(List<dynamic> response) {
    return UserPaddock(
      paddockId: response[0],
      paddockName: response[1],
    );
  }
}

class DeviceData {
  String nodeId;
  List<dynamic> ph;
  List<dynamic> moisture;

  DeviceData(this.nodeId, this.ph, this.moisture);
}
