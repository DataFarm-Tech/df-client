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
			body: const Center(
				child: Text('Main View'),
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
