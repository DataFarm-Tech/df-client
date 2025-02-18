import 'package:datafarm/constants/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:datafarm/widgets/bt_scanner.dart';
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
  late ValueNotifier<String> displayNameNotifier;
  late String userEmail;

  @override
  void initState() {
    _initialise();
    super.initState();
  }

  Future<void> _initialise() async {
    userEmail = AppSettings().getEmail();
    displayNameNotifier = ValueNotifier<String>('');
    _fetchUserDisplayName();
  }

  Future<void> _fetchUserDisplayName() async {
    try {
      final name = await DFDataProvider().getUserDisplayName(userEmail);
      displayNameNotifier.value = name;
    } catch (e) {
      displayNameNotifier.value = 'Error fetching name';
    }
  }

  @override
  void dispose() {
    displayNameNotifier.dispose();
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
                value: ValueListenableBuilder<String>(
                  valueListenable: displayNameNotifier,
                  builder: (context, displayName, child) {
                    return Text(displayName);
                  },
                ),
                onPressed: (context) async {
                  final newName = await showDialog<String>(
                    context: context,
                    builder: (context) {
                      return const EditDisplayNameDialog();
                    },
                  );
                  if (newName != null && newName.isNotEmpty) {
                    displayNameNotifier.value = newName;
                  }
                },
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.account_circle),
                title: const Text('My Account'),
                onPressed: (context) async {
                  // Use the current display name from the notifier
                  final currentFullName = displayNameNotifier.value;
                  final updatedName = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccountView(
                        userFullName: currentFullName,
                        userEmail: userEmail,
                        onDisplayNameChanged: (name) {
                          displayNameNotifier.value = name;
                        },
                      ),
                    ),
                  );

                  // If the display name was updated, update the notifier
                  if (updatedName != null && updatedName.isNotEmpty) {
                    displayNameNotifier.value = updatedName;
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
