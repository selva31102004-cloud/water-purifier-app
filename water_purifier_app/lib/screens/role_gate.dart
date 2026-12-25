import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'dealer_home_screen.dart';
import 'home_screen.dart';

// Role paathu correct screen kaatum
class RoleGate extends StatelessWidget {
  final String uid;

  const RoleGate({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return StreamBuilder(
      stream: db.collection('users').doc(uid).snapshots(),
      builder: (context, user) {
        final role = user.data?.data()?['role'];
        if (role == null) return _message('Loading profile...');
        if (role != 'dealer') return const HomeScreen();

        return StreamBuilder(
          stream: db.collection('dealers').doc(uid).snapshots(),
          builder: (context, dealer) {
            final status = dealer.data?.data()?['status'];
            if (status == 'approved') {
              return const DealerHomeScreen();
            }
            if (status == 'rejected') {
              return _message('Dealer registration rejected');
            }
            return _message('Waiting for admin approval');
          },
        );
      },
    );
  }

  Widget _message(String text) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Purifier Store'),
        actions: const [
          IconButton(icon: Icon(Icons.logout), onPressed: AuthService.logout),
        ],
      ),
      body: Center(child: Text(text, style: const TextStyle(fontSize: 18))),
    );
  }
}
