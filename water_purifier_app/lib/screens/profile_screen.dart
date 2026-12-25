import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import 'notifications_screen.dart';
import 'order_history_screen.dart';
import 'service_booking_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _user = FirebaseAuth.instance.currentUser!;
  late final _doc =
      FirebaseFirestore.instance.collection('users').doc(_user.uid);
  final _phone = TextEditingController();
  final _address = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = (await _doc.get()).data();
    if (!mounted) return;
    _phone.text = data?['phone'] ?? '';
    _address.text = data?['address'] ?? '';
  }

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _doc.update({
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
      });
      messenger.showSnackBar(const SnackBar(content: Text('Profile saved')));
    } on FirebaseException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message ?? 'Save failed')),
      );
    }
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(_user.displayName ?? ''),
            subtitle: Text(_user.email ?? ''),
          ),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
          ),
          TextField(
            controller: _address,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Address'),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: const Text('Save')),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('My Orders'),
            onTap: () => _open(const OrderHistoryScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            onTap: () => _open(const NotificationsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('Service Booking'),
            onTap: () => _open(const ServiceBookingScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              cart.items.clear();
              AuthService.logout();
            },
          ),
        ],
      ),
    );
  }
}
