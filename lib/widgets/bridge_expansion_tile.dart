import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:flutter/material.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:datafarm/services/data/data_classes.dart';

// Edit Bridge Widget
class EditBridgeDialog extends StatefulWidget {
  final String bridgeId;
  final Function refresh;

  const EditBridgeDialog({
    super.key,
    required this.bridgeId,
    required this.refresh,
  });

  @override
  _EditBridgeDialogState createState() => _EditBridgeDialogState();
}

class _EditBridgeDialogState extends State<EditBridgeDialog> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _updateBridgeName(BuildContext context) async {
    try {
      String result = await DFDataProvider().updateBridgeName(
        widget.bridgeId,
        _controller.text,
      );
      if (result == "Bridge update failure") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update bridge name'),
          ),
        );
      } else {
        // Successfully updated
        widget.refresh();
        // Close the dialog after updating
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Handle error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating bridge name: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Bridge'),
      content: TextField(
        controller: _controller,
        focusNode: _focusNode,
        decoration: const InputDecoration(
          hintText: 'Enter new bridge name',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Close'),
        ),
        TextButton(
          onPressed: () {
            _updateBridgeName(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// Delete Bridge Widget
class DeleteBridgeDialog extends StatelessWidget {
  final String bridgeId;
  final Function refresh;

  const DeleteBridgeDialog({
    super.key,
    required this.bridgeId,
    required this.refresh,
  });

  Future<void> _deleteBridge(BuildContext context) async {
    try {
      String result = await DFDataProvider().deleteBridge(bridgeId);
      if (result == "Bridge delete failure") {
        // Display error message if deletion failed through snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete bridge'),
          ),
        );
      } else {
        // Successfully deleted
        refresh();
        // Close the dialog after deletion
        Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting bridge: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Bridge'),
      content: const Text('Are you sure you want to delete this bridge?'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close dialog
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            _deleteBridge(context);
          },
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

// Edit Node Name Widget
class EditNodeNameDialog extends StatelessWidget {
  final String nodeId;
  final List<Node> nodes;

  const EditNodeNameDialog({
    super.key,
    required this.nodeId,
    required this.nodes,
  });

  // TODO: Change the layout to accept user input to change bridge name? and call POST request using API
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
  final bool isExpanded;
  final VoidCallback onExpansionChanged;

  const BridgeExpansionTile({
    super.key,
    required this.bridge,
    required this.refresh,
    required this.isExpanded,
    required this.onExpansionChanged,
  });

  @override
  _BridgeExpansionTileState createState() => _BridgeExpansionTileState();
}

class _BridgeExpansionTileState extends State<BridgeExpansionTile> {
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      initiallyExpanded: widget.isExpanded,
      trailing: widget.isExpanded
          ? const Icon(Icons.keyboard_arrow_up)
          : const Icon(Icons.keyboard_arrow_down),
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: MyTheme.primaryColor,
            child: const Text('B'),
          ),
          const SizedBox(width: 16),
          Text(widget.bridge.bridgeName),
          const Spacer(),
          Text(
            "Version ${widget.bridge.bridgeSwVersion}",
            textAlign: TextAlign.right,
          ),
          // Edit and delete bridge button are both visible only when expanded is true
          Visibility(
            visible: widget.isExpanded,
            child:
                // Edit bridge button
                IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                await showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return EditBridgeDialog(
                      bridgeId: widget.bridge.bridgeId,
                      refresh: widget.refresh,
                    );
                  },
                ).then((_) => widget.refresh());
              },
            ),
          ),
          Visibility(
            visible: widget.isExpanded,
            child:
                // Delete bridge button
                IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                await showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return DeleteBridgeDialog(
                      bridgeId: widget.bridge.bridgeId,
                      refresh: widget.refresh,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      shape: Border.all(color: Colors.transparent),
      onExpansionChanged: (value) {
        widget.onExpansionChanged();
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
