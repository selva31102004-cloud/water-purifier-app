import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final _stream = NotificationService.watchMine();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data!.docs.map((d) => d.data()).toList();
          final now = Timestamp.now();
          list.sort((a, b) => ((b['createdAt'] ?? now) as Timestamp)
              .compareTo((a['createdAt'] ?? now) as Timestamp));
          if (list.isEmpty) {
            return const Center(child: Text('No notifications'));
          }
          return ListView(
            children: [
              for (final n in list)
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text('${n['title']}'),
                  subtitle: Text('${n['body']}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
