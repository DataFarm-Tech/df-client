import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:flutter/material.dart';

class PaddockView extends StatefulWidget {
  final Controller controller;
  const PaddockView({super.key, required this.controller});

  @override
  State<PaddockView> createState() => _PaddockViewState();
}

class _PaddockViewState extends State<PaddockView> {
  late List<Node> nodes;

  Future<bool> refresh() async {
    nodes = await DFDataProvider().getControllerNodes(widget.controller.controllerId);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.controller.controllerName),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: Center(
          child: FutureBuilder<bool>(
            future: refresh(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!) {
                return ListView.builder(
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                      child: Card(
                          elevation: 4,
                          child: ListTile(
                            title: Text(nodes[index].nodeName),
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
                          )),
                    );
                  },
                  itemCount: nodes.length,
                );
              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              } else {
                return const CircularProgressIndicator();
              }
            },
          ),
        ),
      ),
    );
  }
}
