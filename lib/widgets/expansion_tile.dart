import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/dialogs/edit_node_name_dialog.dart';
import 'package:datafarm/utils/dialogs/edit_paddock_dialog.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:flutter/material.dart';

class MyExpansionTile extends StatefulWidget {
  final Paddock paddock;
  final List<Node> nodes;
  final Function refresh;
  const MyExpansionTile({
    super.key,
    required this.paddock,
    required this.nodes,
    required this.refresh,
  });

  @override
  State<MyExpansionTile> createState() => _MyExpansionTileState();
}

class _MyExpansionTileState extends State<MyExpansionTile> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Row(children: [
        Text(widget.paddock.paddockName),
        const Spacer(),
        expanded
            ? IconButton(
                icon: const Icon(
                  Icons.edit,
                ),
                onPressed: () async {
                  await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return EditPaddockDialog(
                        paddockId: widget.paddock.paddockId,
                      );
                    },
                  ).then((_) => widget.refresh());
                },
              )
            : const Spacer(),
      ]),
      shape: Border.all(color: Colors.transparent),
      onExpansionChanged: (value) {
        setState(() {
          expanded = value;
        });
      },
      leading: CircleAvatar(
        backgroundColor: MyTheme.primaryColor,
        child: const Text('P'),
      ),
      children: <Widget>[
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          itemCount: widget.nodes.length, // Number of children list items
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 0, 0),
              child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DeviceDataView(
                          nodeId: widget.nodes[index].nodeId,
                          nodes: widget.nodes,
                        ),
                      ),
                    ).then((_) => widget.refresh());
                  },
                  title: Text(
                    widget.nodes[index].nodeName,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: MyTheme.secondaryColor,
                    child: const Text('N'),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.edit,
                    ),
                    onPressed: () async {
                      await showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return EditNodeNameDialog(
                              nodeId: widget.nodes[index].nodeId,
                              nodes: widget.nodes);
                        },
                      );
                    },
                  )),
            );
          },
        ),
      ],
    );
  }
}
