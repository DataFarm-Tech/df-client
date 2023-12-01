import 'package:flutter/material.dart';
import 'package:settings_ui/settings_ui.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool useMetricSystem = true;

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
                leading: const Icon(Icons.language),
                title: const Text('Language'),
                value: const Text('English'),
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.brightness_4_outlined),
                title: const Text('Theme'),
                value: const Text('Light'),
              ),
            ],
          ),
          SettingsSection(
            title: const Text('Units'),
            tiles: <SettingsTile>[
              SettingsTile.switchTile(
                onToggle: (value) {
                  setState(() {
                    useMetricSystem = !useMetricSystem;
                  });
                },
                initialValue: useMetricSystem,
                leading: const Icon(Icons.numbers),
                title: const Text('Use metric system'),
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.dew_point),
                title: const Text('Degree units'),
                value: const Text('Celcius'),
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.star_border_outlined),
                title: const Text('Some setting'),
                value: const Text('Default'),
              ),
            ],
          )
        ],
      ),
    );
  }
}
