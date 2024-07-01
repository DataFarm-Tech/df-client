import 'package:flutter/material.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:datafarm/services/data/data_classes.dart'; 

// Mock EditBridgeDialog class
class EditBridgeDialog extends StatelessWidget {
  final String bridgeId;

  const EditBridgeDialog({Key? key, required this.bridgeId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Bridge'),
      content: const Text('Editing bridge details...'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Close'),
        ),
      ],
    );
  }
}

// Mock EditNodeNameDialog class
class EditNodeNameDialog extends StatelessWidget {
  final String nodeId;
  final List<Node> nodes;

  const EditNodeNameDialog({Key? key, required this.nodeId, required this.nodes}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Node Name'),
      content: const Text('Editing node name...'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class BridgeExpansionTile extends StatefulWidget {
  final Bridge bridge;
  final Function refresh;

  const BridgeExpansionTile({
    Key? key,
    required this.bridge,
    required this.refresh,
  }) : super(key: key);

  @override
  _BridgeExpansionTileState createState() => _BridgeExpansionTileState();
}

class _BridgeExpansionTileState extends State<BridgeExpansionTile> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: MyTheme.primaryColor,
            child: const Text('B'),
          ),
          const SizedBox(width: 16),
          Text(widget.bridge.bridgeName),
          const Spacer(),
          expanded
              ? IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return EditBridgeDialog(
                          bridgeId: widget.bridge.bridgeId,
                        );
                      },
                    ).then((_) => widget.refresh());
                  },
                )
              : const Spacer(),
        ],
      ),
      shape: Border.all(color: Colors.transparent),
      onExpansionChanged: (value) {
        setState(() {
          expanded = value;
        });
      },
      children: <Widget>[
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: widget.bridge.nodes.length,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 0, 0),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeviceDataView(
                        nodeId: widget.bridge.nodes[index].nodeId,
                        nodes: widget.bridge.nodes,
                      ),
                    ),
                  ).then((_) => widget.refresh());
                },
                title: Text(widget.bridge.nodes[index].nodeName),
                leading: CircleAvatar(
                  backgroundColor: MyTheme.secondaryColor,
                  child: const Text('N'),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return EditNodeNameDialog(
                          nodeId: widget.bridge.nodes[index].nodeId,
                          nodes: widget.bridge.nodes,
                        );
                      },
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}