import 'package:flutter/material.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:datafarm/widgets/bt_scanner.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/views/data/bridge_view.dart';
import 'package:datafarm/views/data/account_view.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/utils/dialogs/edit_display_name_dialog.dart';
import 'package:datafarm/utils/dialogs/edit_serial_number_dialog.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool darkMode = false;
  late Future<String> bridgeId;
  late Future<String> displayName;
  late String userFullName = '';
  late String userEmail = '';

  void refresh() {
    bridgeId = AppSettings().getBridgeId();
    displayName = AppSettings().getDisplayName();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    refresh();
    userEmail = FirebaseAuthProvider().currentUser!.email;
    _fetchUserFullName();
  }

   @override
  void dispose() {
    // Clean up any resources or cancel any async operations if necessary
    super.dispose();
  }

  // Fetch user's full name before Account view is open to avoid delay
  Future<void> _fetchUserFullName() async {
    try {
      String fullName = await DFDataProvider().getUserFullName(userEmail);
      setState(() {
        userFullName = fullName;
      });
    } catch (e) {
      setState(() {
        userFullName = 'Error fetching name';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SettingsList(
        sections: [
          SettingsSection(
            title: const Text('General'),
            tiles: <SettingsTile>[
              SettingsTile.navigation(
                leading: const Icon(Icons.person),
                title: const Text('Display Name'),
                value: FutureBuilder<String>(
                  future: displayName,
                  builder: (context, snapshot) {
                    return Text(snapshot.hasData ? snapshot.data! : '');
                  },
                ),
                onPressed: (context) async {
                  await showDialog(
                    context: context,
                    builder: (context) {
                      return const EditDisplayNameDialog();
                    },
                  ).then((_) {
                    refresh();
                  });
                },
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.account_circle),
                title: const Text('My Account'),
                onPressed: (context) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccountView(
                        userFullName: userFullName,
                        userEmail: userEmail,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          SettingsSection(
            title: const Text('Theme'),
            tiles: <SettingsTile>[
              SettingsTile.switchTile(
                onToggle: (value) {
                  setState(() {
                    darkMode = !darkMode;
                  });
                },
                initialValue: darkMode,
                leading: const Icon(Icons.brightness_4),
                title: const Text('Dark mode'),
              ),
            ],
          ),
          SettingsSection(
            title: const Text('Bridge Setup'),
            tiles: <SettingsTile>[
              SettingsTile.navigation(
                leading: const Icon(Icons.bluetooth),
                title: const Text('Connect to Bridge'),
                value: const Text('Not connected'),
                onPressed: (context) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BTScanner(),
                    ),
                  );
                  return true;
                },
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.upload_rounded),
                title: const Text('Send to Bridge'),
                // value: const Text('Not connected'),
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.numbers),
                title: const Text('Bridge Serial Number'),
                value: FutureBuilder<String>(
                  future: bridgeId,
                  builder: (context, snapshot) {
                    return Text(snapshot.hasData ? snapshot.data! : '');
                  },
                ),
                onPressed: (context) async {
                  await showDialog(
                    context: context,
                    builder: (context) {
                      return const EditSerialNumberDialog();
                    },
                  ).then((_) {
                    refresh();
                  });
                },
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.view_list),
                title: const Text('Show All Bridges'),
                onPressed: (context) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BridgeView(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
