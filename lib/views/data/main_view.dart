import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/data/data_classes.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/logout_dialog.dart';
import 'package:datafarm/views/data/add_paddock_view.dart';
import 'package:datafarm/views/data/add_sensor_view.dart';
import 'package:datafarm/views/data/notifications_view.dart';
import 'package:datafarm/views/data/paddock_view.dart';
import 'package:datafarm/views/other/dev_tools_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:provider/provider.dart';

class UserDevicesView extends StatefulWidget {
  const UserDevicesView({super.key});

  @override
  State<UserDevicesView> createState() => _UserDevicesViewState();
}

class _UserDevicesViewState extends State<UserDevicesView> {
  final _key = GlobalKey<ExpandableFabState>();
  late String userEmail;
  late List<Controller> userPaddocks;
  late Future<List<Controller>> userPaddocksFuture;
  late List<UserNotification> userNotifications;
  late String _selectedTimezone;
  List<String> _timezones = [];

  // MUST BE BLOCed
  @override
  void initState() {
    super.initState();
    _initialise();
    getControllers();
    getNotifications();
  }

  Future<void> _initialise() async {
    userEmail = AppSettings().getEmail();
    _selectedTimezone = AppSettings().getTimezone();
    _timezones = [
      'Australia/Sydney',
      'Australia/Melbourne',
      'Australia/Brisbane',
      'Australia/Adelaide',
      'Australia/Hobart',
      'UTC',
      'America/New_York',
      'Europe/London',
      'Asia/Tokyo',
      'America/Los_Angeles',
      'Europe/Paris',
      'Asia/Shanghai',
      'Asia/Dubai',
      'America/Sao_Paulo',
    ];
  }

  Future<bool> getControllers() async {
    userPaddocksFuture = DFDataProvider().getUserControllers(userEmail);
    userPaddocks = await userPaddocksFuture;
    return true;
  }

  Future<bool> getNotifications() async {
    userNotifications = await DFDataProvider().getUserNotifications(userEmail);
    print('got notifications');
    return true;
  }

  Future<void> refresh() async {
    await getControllers();
    await getNotifications();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 44,
                  width: 44,
                  child: Image.asset('assets/icons/logo.png'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            const Text('Paddocks'),
            const Spacer(),
            const Spacer(),
            IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationsView(
                        notifications: userNotifications,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications)),
          ],
        ),
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 60),
            ListTile(
              title: const Text('Info'),
              leading: const Icon(Icons.info),
              onTap: () {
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
            ),
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: AppSettings().isDarkMode(),
              onChanged: (bool value) async {
                AppSettings().setTheme(value);
                setState(() {});
              },
              secondary: const Icon(Icons.brightness_2),
              controlAffinity: ListTileControlAffinity.trailing,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: DropdownMenu<String>(
                enableSearch: false,
                label: const Text('Set Timezone'),
                initialSelection: _selectedTimezone,
                onSelected: (timezone) async {
                  if (timezone != null) {
                    setState(() {
                      _selectedTimezone = timezone;
                    });
                    await AppSettings().setTimezone(timezone);
                  }
                },
                dropdownMenuEntries: _timezones.map((timezone) {
                  return DropdownMenuEntry(
                    value: timezone,
                    label: timezone,
                  );
                }).toList(),
              ),
            ),
            // const SizedBox(height: 30),
            const Divider(),
            ListTile(
              title: const Text('Developer Tools'),
              leading: const Icon(Icons.developer_mode),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DevToolsView()),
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
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: Center(
          child: FutureBuilder<List<Controller>>(
            future: userPaddocksFuture,
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                if (userPaddocks.isEmpty) {
                  return const Text('It\'s empty in here 🤔');
                } else {
                  return ListView.builder(
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                        child: Card(
                          child: ListTile(
                            title: Text(userPaddocks[index].controllerName),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PaddockView(
                                    controller: userPaddocks[index],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                    itemCount: userPaddocks.length,
                  );
                }
              } else if (snapshot.hasError) {
                return Center(
                  child: Column(
                    children: [
                      Text('${snapshot.error}'),
                      ElevatedButton(
                        child: const Text('Refresh'),
                        onPressed: () async {
                          await refresh();
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                );
              } else {
                return const CircularProgressIndicator();
              }
            },
          ),
        ),
      ),
      floatingActionButtonLocation: ExpandableFab.location,
      floatingActionButton: ExpandableFab(
        key: _key,
        distance: 120.0,
        childrenAnimation: ExpandableFabAnimation.none,
        fanAngle: 60,
        openButtonBuilder: RotateFloatingActionButtonBuilder(
          child: const Icon(Icons.add),
        ),
        overlayStyle: ExpandableFabOverlayStyle(
          color: Colors.black.withValues(alpha: 0.5),
          blur: 5,
        ),
        children: [
          FloatingActionButton.extended(
            heroTag: 'addSensorTag',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddSensorView(
                    userPaddocks: userPaddocks,
                  ),
                ),
              ).then((_) => refresh());
              _key.currentState!.toggle();
            },
            label: const Row(
              children: [
                Text('Sensor'),
                SizedBox(width: 5),
                Icon(Icons.sensors),
              ],
            ),
          ),
          FloatingActionButton.extended(
            heroTag: 'addPaddockButton',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddPaddockView(),
                ),
              ).then((_) => refresh());
              _key.currentState!.toggle();
            },
            label: const Row(
              children: [
                Text('Paddock'),
                SizedBox(width: 5),
                Icon(Icons.lan_outlined),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
