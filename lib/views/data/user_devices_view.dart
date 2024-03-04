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
  late Future<List<UserPaddock>> userPaddocks;
  late String userEmail;

  // MUST BE BLOCed
  @override
  void initState() {
    //post user to database if they do not exist already
    DFDataProvider().postUser(FirebaseAuthProvider().currentUser!.email);
    userEmail = FirebaseAuthProvider().currentUser!.email;
    userPaddocks = DFDataProvider().getUserPaddocks(userEmail);
    print("here");

    super.initState();
  }

  Future<void> refresh() async {
    setState(() {
      userPaddocks = DFDataProvider().getUserPaddocks(userEmail);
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
                    child: Text(
                      userEmail,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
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
              title: const Text('Developer Tools'),
              leading: const Icon(Icons.developer_mode),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DevToolsView()),
                ).then((_) => refresh());
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: FutureBuilder<List<UserPaddock>>(
          future: userPaddocks,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // extracting the user data
              List<UserPaddock> paddocks = snapshot.data!;

              return RefreshIndicator(
                onRefresh: refresh,
                child: ListView.separated(
                  itemBuilder: (context, index) {
                    return ListTile(
                      onTap: () {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => DeviceDataView(
                        //       nodeId: paddocks[index].nodeId,
                        //     ),
                        //   ),
                        // ).then((_) => refresh());
                      },
                      title: Text(paddocks[index].paddockName,
                          style: const TextStyle(color: Colors.white)),
                      trailing: const Icon(Icons.more_vert),
                    );
                  },
                  itemCount: paddocks.length,
                  separatorBuilder: (BuildContext context, int index) {
                    return const Divider(
                      thickness: 2,
                    );
                  },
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
            refresh();
          });
        },
        isExtended: true,
        label: const Text('Add Device'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
