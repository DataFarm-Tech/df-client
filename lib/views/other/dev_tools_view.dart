import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DevToolsView extends StatefulWidget {
  const DevToolsView({super.key});

  @override
  State<DevToolsView> createState() => _DevToolsViewState();
}

class _DevToolsViewState extends State<DevToolsView> {
  TextEditingController hostController = TextEditingController();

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
                decoration: const InputDecoration(
                  labelText: 'Update Host',
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  appSettings.host = hostController.text;
                },
                child: const Text('Update Host'),
              ),
            ],
          ),
        ));
  }
}
