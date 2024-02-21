import 'package:datafarm/constants/appSettings.dart';
import 'package:datafarm/constants/routes.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/logout_dialog.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:datafarm/views/other/dev_tools_view.dart';
import 'package:datafarm/views/other/settings_view.dart';
import 'package:datafarm/views/other/setup_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserDevicesView extends StatefulWidget {
  const UserDevicesView({super.key});

  @override
  State<UserDevicesView> createState() => _UserDevicesViewState();
}

class _UserDevicesViewState extends State<UserDevicesView> {
  late Future<List<UserDevice>> userData;
  late Future<String> userName;

  // MUST BE BLOCed
  @override
  void initState() {
    //post user to database if they do not exist already
    // DFDataProvider().postUser(FirebaseAuthProvider().currentUser!.email, firstName, lastName)
    userData = DFDataProvider().getUserDevices();
    // userName = FirebaseAuthProvider().currentUser!.email;
    userName = FirebaseAuthProvider().getDisplayName();
    super.initState();
  }

  Future<void> refresh() async {
    setState(() {
      userData = DFDataProvider().getUserDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DataFarm'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.info),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          // Important: Remove any padding from the ListView.
          padding: EdgeInsets.zero,
          children: [
            // padding: const EdgeInsets.all(horizontal: 16.0),
            DrawerHeader(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/icons/icon_side.png'),
                  fit: BoxFit.fitWidth,
                  scale: 2,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    bottom: 2.0,
                    left: 4.0,
                    child: FutureBuilder<String>(
                        future: userName,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return Text(
                              snapshot.data!,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            );
                          } else {
                            return const CircularProgressIndicator();
                          }
                        }),
                  )
                ],
              ),
            ),
            ListTile(
              title: const Text('Profile'),
              leading: const Icon(Icons.account_circle),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Setup'),
              leading: const Icon(Icons.phonelink_setup),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SetupView()),
                );
              },
            ),
            ListTile(
              title: const Text('Settings'),
              leading: const Icon(Icons.settings),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsView()),
                );
              },
            ),
            ListTile(
              title: const Text('Logout'),
              leading: const Icon(Icons.logout),
              onTap: () async {
                Navigator.pop(context);
                final shouldLogout = await showLogOutDialog(context);
                if (shouldLogout && context.mounted) {
                  context.read<AuthBloc>().add(const LogOut());
                }
              },
            ),
            const SizedBox(height: 50),
            const Divider(),
            ListTile(
              title: const Text('Dev toolss'),
              leading: const Icon(Icons.developer_mode),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DevToolsView()),
                );
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: FutureBuilder<List<UserDevice>>(
          future: userData,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // extracting the user data
              List<UserDevice> devices = snapshot.data!;

              return RefreshIndicator(
                onRefresh: refresh,
                child: ListView.builder(
                  itemBuilder: (context, index) {
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      key: ValueKey(devices[index]),
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DeviceDataView(
                                nodeId: devices[index].nodeId,
                              ),
                            ),
                          ).then((_) {
                            setState(() {
                              refresh();
                            });
                          });
                        },
                        title: Text(devices[index].nodeName),
                      ),
                    );
                  },
                  itemCount: devices.length,
                ),
              );
            } else if (snapshot.hasError) {
              return Text('${snapshot.error}');
            } else {
              return const CircularProgressIndicator();
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(addDeviceRoute).then((_) {
            setState(() {
              refresh();
            });
          });
        },
        isExtended: true,
        label: const Text('Add Device'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
