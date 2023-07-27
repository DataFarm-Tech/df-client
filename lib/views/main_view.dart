import 'package:datafarm_client/constants/routes.dart';
import 'package:datafarm_client/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm_client/utils/dialogs/logout_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/auth/bloc/auth_event.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final List myTiles = ['A', 'B', 'C', 'D'];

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
      body: ReorderableListView(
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
                title: Text(tile),
                trailing: const Icon(Icons.arrow_forward_ios_rounded),
              ),
            )
        ],
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (oldIndex < newIndex) newIndex--;
            final curTile = myTiles.removeAt(oldIndex);
            myTiles.insert(newIndex, curTile);
          });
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
