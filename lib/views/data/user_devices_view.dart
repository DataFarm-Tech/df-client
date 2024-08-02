import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/delete_account_dialog.dart';
import 'package:datafarm/utils/dialogs/logout_dialog.dart';
import 'package:datafarm/views/data/add_device_view.dart';
import 'package:datafarm/views/other/dev_tools_view.dart';
import 'package:datafarm/views/other/settings_view.dart';
import 'package:datafarm/widgets/expansion_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserDevicesView extends StatefulWidget {
  const UserDevicesView({super.key});

  @override
  State<UserDevicesView> createState() => _UserDevicesViewState();
}

class _UserDevicesViewState extends State<UserDevicesView> {
  late String userEmail;
  late Future<String> displayName;
  late List<String> userBridgeIds;
  late List<Paddock> userPaddocks;
  late List<List<Node>> allNodes;

  // MUST BE BLOCed
  @override
  void initState() {
    //post user to database if they do not exist already
    userEmail = FirebaseAuthProvider().currentUser!.email;
    displayName = DFDataProvider().getUserDisplayName(userEmail);
    super.initState();
  }

  Future<bool> initAllNodes() async {
    var userBridges = await DFDataProvider().getUserBridges(userEmail);
    userBridgeIds = userBridges.map((e) => e.bridgeId).toList();
    userPaddocks = await DFDataProvider().getUserPaddocks(userEmail);
    allNodes = await DFDataProvider().getPaddockNodes(userPaddocks);
    return true;
  }

  Future<void> refresh() async {
    await initAllNodes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Info'),
                    content: const Text('This page displays your devices\'s information.'),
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
                      future: displayName,
                      builder: (context, snapshot) {
                        return Text(snapshot.hasData ? snapshot.data! : '');
                      },
                    ),
                  )
                ],
              ),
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
            ListTile(
              title: const Text('Delete Account'),
              leading: const Icon(Icons.delete_forever,
                  color: Color.fromARGB(255, 138, 14, 14)),
              onTap: () async {
                Navigator.pop(context);
                final shouldLogout = await showDeleteAccountDialog(context);
                if (shouldLogout) {
                  //call delete account function
                  await DFDataProvider().deleteUser(userEmail);
                  if (context.mounted) {
                    //take user to login screen
                    context.read<AuthBloc>().add(const LogOut());
                  }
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
      body: RefreshIndicator(
        onRefresh: refresh,
        child: Center(
          child: FutureBuilder<bool>(
            future: initAllNodes(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!) {
                return ListView.builder(
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                      child: Card(
                        elevation: 4,
                        child: MyExpansionTile(
                          paddock: userPaddocks[index],
                          nodes: allNodes[index],
                          refresh: refresh,
                        ),
                      ),
                    );
                  },
                  itemCount: userPaddocks.length,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddDeviceView(
                userPaddocks: userPaddocks,
                userBridgeIds: userBridgeIds,
              ),
            ),
          ).then((_) {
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
