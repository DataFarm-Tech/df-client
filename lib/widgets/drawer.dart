import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/utils/dialogs/logout_dialog.dart';
import 'package:datafarm/views/other/dev_tools_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        // Important: Remove any padding from the ListView.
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
            },
            secondary: const Icon(Icons.brightness_2),
            controlAffinity: ListTileControlAffinity.trailing,
          ),
          const SizedBox(height: 30),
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
              print('Logout tapped');
              Navigator.pop(context);
              print('Context popped');
              final shouldLogout = await showLogOutDialog(context);
              if (shouldLogout && context.mounted) {
                print('Context mounted');
                context.read<AuthBloc>().add(const LogOut());
                print('Logout sent');
              }
            },
          ),
        ],
      ),
    );
  }
}
