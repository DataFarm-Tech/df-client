import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:flutter/material.dart';

class MyExpansionTile extends StatelessWidget {
  final String title;
  final List<Node> nodes;
  const MyExpansionTile({super.key, required this.title, required this.nodes});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(title),
      leading: CircleAvatar(
        backgroundColor: MyTheme.primaryColor,
        child: const Text(
          'P',
        ),
      ),
      children: <Widget>[
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          itemCount: nodes.length, // Number of children list items
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeviceDataView(
                        nodeId: nodes[index].nodeId,
                      ),
                    ),
                  );
                },
                title: Text(
                  nodes[index].nodeName,
                  style: const TextStyle(color: Colors.white),
                ),
                leading: CircleAvatar(
                  backgroundColor: MyTheme.secondaryColor,
                  child: const Text(
                    'N',
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
