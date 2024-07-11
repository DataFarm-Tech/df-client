import 'package:flutter/material.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/services/data/df_data_provider.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  late String userEmail;
  String userFullName = ''; 

  @override
  void initState() {
    super.initState();
    userEmail = FirebaseAuthProvider().currentUser!.email;
    _fetchUserFullName();
  }

  Future<void> _fetchUserFullName() async {
    try {
      String fullName = await DFDataProvider().getUserFullName(userEmail);
      setState(() {
        userFullName = fullName;
      });
    } catch (e) {
      // Handle error, e.g., by showing a message or setting a default value
      setState(() {
        userFullName = 'Error fetching name';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Info'),
                    content: const Text(
                        'This page displays your account\'s information.'),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  );
                },
              );
            },
            icon: const Icon(Icons.info),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: $userEmail'),
            Text('Full Name: $userFullName'),
          ],
        ),
      ),
    );
  }
}
