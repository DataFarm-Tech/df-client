class User {
  final String email;
  final String firstName;
  final String lastname;
  final String password;
  User(
      {required this.email,
      required this.firstName,
      required this.lastname,
      required this.password});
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

  factory Node.fromJSON(Map<String, dynamic> json) {
    return Node(
      nodeId: json['nodeId'],
      nodeName: json['name'],
    );
  }
}

class Controller {
  final String controllerId;
  final String controllerName;

  Controller({required this.controllerId, required this.controllerName});

  factory Controller.fromResponse(List<dynamic> response) {
    return Controller(
      controllerId: response[0].toString(),
      controllerName: response[1],
    );
  }

  factory Controller.fromJSON(Map<String, dynamic> json) {
    return Controller(controllerId: json['controllerId'], controllerName: json['name']);
  }
}

class DeviceData {
  String nodeId;
  List<dynamic> ph;
  List<dynamic> moisture;
  List<dynamic> nitrogen;

  DeviceData(this.nodeId, this.ph, this.moisture, this.nitrogen);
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
