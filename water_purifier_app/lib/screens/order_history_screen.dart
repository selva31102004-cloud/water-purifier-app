import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late final _orders = FirebaseFirestore.instance
      .collection('orders')
      .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder(
        stream: _orders,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!.docs.map((d) => d.data()).toList();
          final now = Timestamp.now();
          orders.sort((a, b) => ((b['createdAt'] ?? now) as Timestamp)
              .compareTo((a['createdAt'] ?? now) as Timestamp));
          if (orders.isEmpty) {
            return const Center(child: Text('No orders yet'));
          }
          return ListView(
            children: [
              for (final o in orders)
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: ListTile(
                    title: Text('₹${o['total']}  •  ${o['status']}'),
                    subtitle: Text([
                      for (final item in o['items'] as List)
                        '${item['name']} x ${item['quantity']}',
                      'Payment: ${o['paymentStatus']}',
                    ].join('\n')),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
