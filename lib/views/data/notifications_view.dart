import 'package:datafarm/services/data/data_classes.dart';
import 'package:flutter/material.dart';

class NotificationsView extends StatefulWidget {
  final List<UserNotification> notifications;
  const NotificationsView({super.key, required this.notifications});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  @override
  Widget build(BuildContext context) {
    final notifications = widget.notifications;
    return ListView.builder(
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Card(
            child: ListTile(
              title: Text('${notifications[index].deviceId}: ${notifications[index].message}'),
            ),
          ),
        );
      },
      itemCount: notifications.length,
    );
  }
}
