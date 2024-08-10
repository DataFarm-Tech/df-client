import 'package:flutter/material.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:datafarm/widgets/bt_scanner.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/edit_display_name_dialog.dart';
import 'package:datafarm/views/data/bridge_view.dart';
import 'package:datafarm/views/data/account_view.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool darkMode = false;
  late Future<String> displayName;
  late String userEmail;

  @override
  void initState() {
    super.initState();
    userEmail = FirebaseAuthProvider().currentUser!.email;
    displayName = _fetchUserDisplayName();
  }

  Future<String> _fetchUserDisplayName() async {
    try {
      return await DFDataProvider().getUserDisplayName(userEmail);
    } catch (e) {
      return 'Error fetching name';
    }
  }

  void refresh() {
    setState(() {
      displayName = _fetchUserDisplayName();
    });
  }

  @override
  void dispose() {
    // Clean up any resources or cancel any async operations if necessary
    super.dispose();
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
                onPressed: (context) async {
                  // Fetch the display name before navigating
                  String currentFullName = await _fetchUserDisplayName();
                  final updatedName = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccountView(
                        userFullName: currentFullName,
                        userEmail: userEmail,
                        onDisplayNameChanged: (name) {
                          setState(() {
                            displayName = Future.value(name);
                          });
                        },
                      ),
                    ),
                  );

                  // If the display name was updated, update the UI
                  if (updatedName != null) {
                    setState(() {
                      currentFullName = updatedName;
                      displayName = Future.value(updatedName);
                    });
                  }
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
                leading: const Icon(Icons.upload_rounded),
                title: const Text('Send WiFi credentials to Bridge'),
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
