import 'dart:convert';

import 'package:datafarm_client/constants/routes.dart';
import 'package:datafarm_client/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm_client/utils/dialogs/logout_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../services/auth/bloc/auth_event.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  late Future<UserData> _userData;

  @override
  void initState() {
    _userData = getUserData();
    super.initState();
  }

  Future<UserData> getUserData() async {
    const host = '172.105.191.145';
    const port = 8000;
    const endPoint = '/get-user-data';
    const userId = 'lucasaponso123';

    final http.Client client = http.Client();

    final response = await client.get(Uri.http('$host:$port', '$endPoint/$userId'));

    // if successful
    if (response.statusCode == 200) {
      final receivedData = jsonDecode(response.body) as List<dynamic>;
      return UserData(devices: receivedData);
    } else {
      throw Exception('Failed to fetch data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Devices'),
        actions: [
          IconButton(
            onPressed: () async {
              final shouldLogout = await showLogOutDialog(context);
              if (shouldLogout && context.mounted) {
                context.read<AuthBloc>().add(const AuthEventLogOut());
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: FutureBuilder<UserData>(
          future: _userData,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              // extracting the user data
              UserData userData = snapshot.data!;
              List myTiles = userData.devices;

              // rendering data as a list view
              return ReorderableListView(
                children: [
                  for (final tile in myTiles)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      key: ValueKey(tile),
                      child: ListTile(
                        onTap: () {
                          Navigator.of(context).pushNamed(deviceViewRoute);
                        },
                        title: Text(tile.toString()),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded),
                      ),
                    )
                ],
                onReorder: (oldIndex, newIndex) {
                  setState(
                    () {
                      if (oldIndex < newIndex) newIndex--;
                      final curTile = myTiles.removeAt(oldIndex);
                      myTiles.insert(newIndex, curTile);
                    },
                  );
                },
              );
            } else if (snapshot.hasError) {
              return Text('${snapshot.error}');
            } else {
              return const CircularProgressIndicator();
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed(addDeviceRoute);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class UserData {
  // final List<Device> devices;
  final List<dynamic> devices;
  const UserData({required this.devices});
}

class Device {
  // final String macAddr;
  // final String nodeId;
  // const Device({required this.macAddr, required this.nodeId});

  final dynamic value;
  Device(this.value);
}
