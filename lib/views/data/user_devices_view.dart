import 'package:datafarm/constants/routes.dart';
import 'package:datafarm/services/bloc/df_bloc.dart';
import 'package:datafarm/services/bloc/df_state.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/logout_dialog.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/bloc/df_event.dart';

class UserDevicesView extends StatefulWidget {
  const UserDevicesView({super.key});

  @override
  State<UserDevicesView> createState() => _UserDevicesViewState();
}

class _UserDevicesViewState extends State<UserDevicesView> {
  late Future<UserDevices> _userData;

  // MUST BE BLOCed
  @override
  void initState() {
    _userData = DFDataProvider().getUserDevices();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DFBloc, DFState>(
      listener: (context, state) async {
        if (state is DisplayDeviceData) {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DeviceDataView(
                nodeId: state.nodeId,
                // ph: state.deviceData!.ph,
                // moisture: state.deviceData!.moisture,
              ),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Devices'),
          actions: [
            IconButton(
              onPressed: () async {
                final shouldLogout = await showLogOutDialog(context);
                if (shouldLogout && context.mounted) {
                  context.read<DFBloc>().add(const LogOut());
                }
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: Center(
          child: FutureBuilder<UserDevices>(
            future: _userData,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                // extracting the user data
                UserDevices userData = snapshot.data!;
                List devices = userData.devices;

                return ReorderableListView(
                  children: [
                    for (final device in devices)
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        key: ValueKey(device),
                        child: ListTile(
                          onTap: () {
                            context.read<DFBloc>().add(GetDeviceData(
                                  nodeId: device.toString(),
                                ));
                          },
                          title: Text(device.toString()),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded),
                        ),
                      )
                  ],
                  onReorder: (oldIndex, newIndex) {
                    setState(
                      () {
                        if (oldIndex < newIndex) newIndex--;
                        final curTile = devices.removeAt(oldIndex);
                        devices.insert(newIndex, curTile);
                      },
                    );
                  },
                );
              } else if (snapshot.hasError) {
                return Text('${snapshot.error}');
              } else {
                return const CircularProgressIndicator();
              }
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).pushNamed(addDeviceRoute);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
