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
      nodeId: json['node_id'],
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
    return Controller(controllerId: json['controller_id'], controllerName: json['name']);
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
  final List<Node> nodes;

  Bridge({
    required this.bridgeId,
    this.bridgeName = '',
    this.nodes = const [],
  });

  factory Bridge.fromJson(Map<String, dynamic> json) {
    var nodeList = json['nodes'] as List? ?? [];
    List<Node> nodesList = nodeList.map((node) => Node.fromResponse(node)).toList();

    return Bridge(
      bridgeId: json['bridgeId'],
      bridgeName: json['bridgeName'] ?? '',
      nodes: nodesList,
    );
  }
}

class UserNotification {
  final String deviceId;
  final String code;
  final String message;
  final String timestamp;

  UserNotification({
    required this.deviceId,
    required this.code,
    required this.message,
    required this.timestamp,
  });

  factory UserNotification.fromJson(Map<String, dynamic> json) {
    return UserNotification(
      deviceId: json['device_id'],
      code: json['code'],
      message: json['message'],
      timestamp: json['timestamp'],
    );
  }
}
