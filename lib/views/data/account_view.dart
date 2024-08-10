import 'package:flutter/material.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/utils/dialogs/edit_account_dialog.dart';

class AccountView extends StatefulWidget {
  final String userFullName;
  final String userEmail;
  final Function(String)?
      onDisplayNameChanged; // Callback function to update the display name

  const AccountView({
    super.key,
    required this.userFullName,
    required this.userEmail,
    this.onDisplayNameChanged,
  });

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  late String userFullName;
  late String userEmail;

  @override
  void initState() {
    super.initState();
    // Initialise the user's full name and email taken from the SettingsView
    userFullName = widget.userFullName;
    userEmail = widget.userEmail;
  }

  Future<void> refresh() async {
    // Get the user's full name from the server after updating it
    try {
      final response = await DFDataProvider().getUserDisplayName(userEmail);
      setState(() {
        userFullName = response;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error getting user display name'),
        ),
      );
    }
  }

  // TODO: Implement delete account function that deletes all bridges and paddocks connected to the account and the account itself
  // Delete account function
  void _deleteAccount(String email) async {
    // Delete all bridges and paddocks connected to the account
    print('Attempting to delete account for email: $email');
    // try {
    //   String result = await DFDataProvider().deleteUser(email);
    //   print(result);
    //   if (result == "User delete failure") {
    //     // Display error message if deletion failed through snackbar
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       const SnackBar(
    //         content: Text('Failed to delete user'),
    //       ),
    //     );
    //   }
    // } catch (e) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text('Error deleting user: $e'),
    //     ),
    //   );
    // }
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
          padding: const EdgeInsets.fromLTRB(
              padding, padding + 10, padding, padding),
          child: Column(
            children: [
              // User's Profile Picture by Initials
              Stack(
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: MyTheme.primaryColor, // Border color
                          width: 3, // Border width
                        ),
                        color: Colors.white, // Background color
                      ),
                      child: Center(
                        child: Text(
                          userFullName.isEmpty
                              ? '?'
                              : userFullName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 72,
                          ),
                        ),
                      ),
                    ),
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

              // User's Full Name and Email
              Form(
                child: Column(
                  children: [
                    TextFormField(
                      readOnly: true,
                      controller: TextEditingController(text: userFullName),
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(
                          Icons.person,
                          color: MyTheme.primaryColor,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 123, 123, 123),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(24),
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
                        prefixIcon: Icon(
                          Icons.email,
                          color: MyTheme.primaryColor,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 123, 123, 123),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(24),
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
                        onPressed: () async {
                          final result = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext context) {
                              return EditAccountDialog(
                                oldFullName: userFullName,
                                oldEmail: userEmail,
                              );
                            },
                          );

                          // If dialog = true, update the profile and refresh the page
                          if (result == true) {
                            await refresh();
                            if (widget.onDisplayNameChanged != null) {
                              widget.onDisplayNameChanged!(userFullName);
                            }
                          }
                        },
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
                                  fontSize: 12,
                                ),
                              )
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            // Show a dialog to confirm deletion that asks for user's email as a confirmation
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                TextEditingController emailController =
                                    TextEditingController();
                                return AlertDialog(
                                  title: const Text('Delete Account'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const Text(
                                          'You are deleting this account. Is this what you want?'),
                                      const SizedBox(height: 16),
                                      TextField(
                                        controller: emailController,
                                        decoration: const InputDecoration(
                                          labelText:
                                              'Enter your email to confirm',
                                          border: OutlineInputBorder(),
                                        ),
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                    ],
                                  ),
                                  actions: <Widget>[
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        if (emailController.text.isNotEmpty) {
                                          // Check if the email is correct
                                          if (emailController.text !=
                                              userEmail) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'The email you entered does not match the account\'s email.'),
                                              ),
                                            );
                                            // Return to prevent further execution
                                            return;
                                          } else {
                                            _deleteAccount(
                                                emailController.text);
                                            // Successfully deleted the user so log them out
                                            context
                                                .read<AuthBloc>()
                                                .add(const LogOut());
                                          }
                                          Navigator.of(context).popUntil(
                                              (route) => route.isFirst);
                                        } else {
                                          // Show an error message if the email is empty
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Please enter your email to confirm.'),
                                            ),
                                          );
                                        }
                                      },
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent.withOpacity(0.1),
                            elevation: 0,
                            foregroundColor: Colors.red,
                            shape: const StadiumBorder(),
                            side: BorderSide.none,
                          ),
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
