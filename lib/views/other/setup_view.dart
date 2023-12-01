import 'package:datafarm/widgets/bt_scanner.dart';
import 'package:flutter/material.dart';
import 'package:settings_ui/settings_ui.dart';

class SetupView extends StatelessWidget {
  const SetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup'),
      ),
      body: SettingsList(
        sections: [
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
            ],
          ),
          SettingsSection(
            title: const Text('Other'),
            tiles: <SettingsTile>[
              SettingsTile.navigation(
                leading: const Icon(Icons.settings),
                title: const Text('Some setting'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
