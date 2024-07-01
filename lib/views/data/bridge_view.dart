import 'package:flutter/material.dart';
import 'package:datafarm/widgets/bridge_expansion_tile.dart';
import 'package:datafarm/services/data/data_classes.dart'; 

// Mock data for bridges and nodes
final List<Bridge> demoBridges = [
  Bridge(
    bridgeId: '1',
    bridgeName: 'Bridge 1',
    nodes: [
      const Node(nodeId: '101', nodeName: 'Node 1'),
      const Node(nodeId: '102', nodeName: 'Node 2'),
    ],
  ),
  Bridge(
    bridgeId: '2',
    bridgeName: 'Bridge 2',
    nodes: [
      const Node(nodeId: '201', nodeName: 'Node A'),
      const Node(nodeId: '202', nodeName: 'Node B'),
      const Node(nodeId: '203', nodeName: 'Node C'),
    ],
  ),
  // Add more bridges as needed
];

class BridgeView extends StatefulWidget {
  const BridgeView({super.key});

  @override
  State<BridgeView> createState() => _BridgeViewState();
}

class _BridgeViewState extends State<BridgeView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Bridges'),
        actions: [
          IconButton(
            onPressed: () {
              // Display alert dialog with info about the bridge page
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Info'),
                    content: const Text(
                        'This page displays all bridges in the system.'),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  );
                },
              );
            },
            icon: const Icon(Icons.info),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView(
          // Map the list of bridges to a list of BridgeExpansionTile widgets
          children: demoBridges.map((bridge) {
            return Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: BridgeExpansionTile(
                bridge: bridge,
                refresh: () => setState(() {}),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

