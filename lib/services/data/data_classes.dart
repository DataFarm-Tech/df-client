class Node {
  final String nodeId;
  final String nodeName;
  const Node({required this.nodeId, required this.nodeName});

  factory Node.fromResponse(List<dynamic> response) {
    return Node(
      nodeId: response[0],
      nodeName: response[1],
    );
  }
}

class Paddock {
  final String paddockId;
  final String paddockName;

  Paddock({required this.paddockId, required this.paddockName});

  factory Paddock.fromResponse(List<dynamic> response) {
    print(response);
    return Paddock(
      paddockId: response[0].toString(),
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

class LocationCoords {
  double latitude;
  double longitude;

  LocationCoords(this.latitude, this.longitude);

  @override
  String toString() {
    return '$latitude,$longitude';
  }
}
