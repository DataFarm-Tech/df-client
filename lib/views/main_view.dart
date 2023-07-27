import 'package:datafarm_client/constants/routes.dart';
import 'package:datafarm_client/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm_client/sql/sql_service.dart';
import 'package:datafarm_client/utils/dialogs/logout_dialog.dart';
import 'package:datafarm_client/views/devices_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/auth/bloc/auth_event.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  var userId = 'lucasaponso123';
  SqlService sqlService = SqlService();

  @override
  void initState() async {
    await sqlService.connect(userId: userId);
    super.initState();
  }

  @override
  void dispose() async {
    await sqlService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Notes'),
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
          // action button, that takes MenuAction as input
        ],
      ),
      body: StreamBuilder(
        // asks the sql service to grab data with configured user id
        stream: sqlService.getUserData(),
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            // once data is received, render the device list
            case ConnectionState.waiting:
            case ConnectionState.active:
              return const DevicesListView();
            // return progress indicator for other states
            default:
              return const Center(child: CircularProgressIndicator());
          }
        },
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
