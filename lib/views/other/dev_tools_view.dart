import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DevToolsView extends StatefulWidget {
  const DevToolsView({Key? key}) : super(key: key);

  @override
  State<DevToolsView> createState() => _DevToolsViewState();
}

class _DevToolsViewState extends State<DevToolsView> {
  TextEditingController hostController = TextEditingController();
  bool showError = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Tools'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<AppSettings>(
              builder: (context, appSettings, child) {
                return Text('Current Host: ${appSettings.host}');
              },
            ),
            TextField(
              controller: hostController,
              decoration: InputDecoration(
                labelText: 'Update Host',
                errorText: showError ? 'Host cannot be empty' : null,
              ),
            ),
            ElevatedButton(
              onPressed: () {
                String newHost = hostController.text.trim(); // Remove leading and trailing whitespaces
                if (newHost.isNotEmpty) {
                  Provider.of<AppSettings>(context, listen: false).host = newHost;
                  setState(() {
                    showError = false;
                  });
                } else {
                  setState(() {
                    showError = true;
                  });
                }
              },
              child: const Text('Update Host'),
            ),
          ],
        ),
      ),
    );
  }
}
