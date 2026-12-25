import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    await messaging.subscribeToTopic('all_users');
    // Login aana user oda phone token ah save pannum
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user == null) return;
      final token = await messaging.getToken();
      final doc =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      try {
        // Register aana udane profile create aaga konjam neram aagum
        await doc.snapshots().firstWhere((s) => s.exists);
        await doc.update({'fcmToken': token});
        debugPrint('FCM TOKEN saved: $token');
      } on FirebaseException catch (e) {
        debugPrint('Token save error: ${e.message}');
      }
    });

    // App open la irukkum bodhu varra message
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('${n.title}: ${n.body}')),
      );
    });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMine() =>
      FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
          .snapshots();
}
