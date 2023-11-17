class UserDevices {
  final List<dynamic> devices;
  const UserDevices({required this.devices});
}

class DeviceData {
  String nodeId;
  List<dynamic> ph;
  List<dynamic> moisture;

  DeviceData(this.nodeId, this.ph, this.moisture);
}
