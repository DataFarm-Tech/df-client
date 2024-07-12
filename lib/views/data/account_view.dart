import 'package:datafarm/constants/theme.dart';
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
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(padding),
          child: Column(
            children: [
              // -- IMAGE with ICON
              Stack(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        // TODO: Change the image to the user's profile picture
                        child: const Image(
                            image: AssetImage('assets/icons/icon.png'))),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          color: MyTheme.primaryColor),
                      child:
                          const Icon(Icons.edit, color: Colors.black, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),

              // -- Form Fields
              Form(
                child: Column(
                  children: [
                    TextFormField(
                      readOnly: true,
                      controller: TextEditingController(text: userFullName),
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        prefixIcon:
                            Icon(Icons.person, color: MyTheme.primaryColor),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color.fromARGB(255, 123, 123, 123), width: 2),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      onTap: () {
                        // Disable onTap event to prevent keyboard from showing up
                        FocusScope.of(context).unfocus();
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      readOnly: true,
                      controller: TextEditingController(text: userEmail),
                      decoration: InputDecoration(
                        labelText: "Email",
                        prefixIcon:
                            Icon(Icons.email, color: MyTheme.primaryColor),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color.fromARGB(255, 123, 123, 123), width: 2),
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      onTap: () {
                        // Disable onTap event to prevent keyboard from showing up
                        FocusScope.of(context).unfocus();
                      },
                    ),
                    const SizedBox(height: 20),

                    // Edit Profile Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                            backgroundColor: MyTheme.primaryColor,
                            side: BorderSide.none,
                            shape: const StadiumBorder()),
                        child: const Text(
                          "Edit Profile",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // -- Created Date and Delete Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text.rich(
                          TextSpan(
                            text: "Date Created: ",
                            style: TextStyle(fontSize: 12),
                            children: [
                              TextSpan(
                                  text: "N/A",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12))
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.redAccent.withOpacity(0.1),
                              elevation: 0,
                              foregroundColor: Colors.red,
                              shape: const StadiumBorder(),
                              side: BorderSide.none),
                          child: const Text("Delete"),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
