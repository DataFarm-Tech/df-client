class UserDevices {
  final List<dynamic> devices;
  const UserDevices({required this.devices});
}

class DeviceData {
  List<dynamic> ph;
  List<dynamic> moisture;

  DeviceData(this.ph, this.moisture);
}
