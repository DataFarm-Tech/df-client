class User {
  final String email;
  final String firstName;
  final String lastname;

  User({required this.email, required this.firstName, required this.lastname});
}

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

// Class to represent a bridge
class Bridge {
  final String bridgeId;
  final String bridgeName;
  final double bridgeSwVersion;
  final List<Node> nodes;

  Bridge({
    required this.bridgeId,
    this.bridgeName = '',
    this.bridgeSwVersion = 0,
    this.nodes = const [],
  });

  factory Bridge.fromJson(Map<String, dynamic> json) {
    var nodeList = json['nodes'] as List? ?? [];
    List<Node> nodesList =
        nodeList.map((node) => Node.fromResponse(node)).toList();

    return Bridge(
      bridgeId: json['bridgeId'],
      bridgeName: json['bridgeName'] ?? '',
      nodes: nodesList,
    );
  }
}
