import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ServiceBookingScreen extends StatefulWidget {
  const ServiceBookingScreen({super.key});

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  static const _types = ['Installation', 'Filter change', 'Repair', 'Cleaning'];

  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final _user = FirebaseAuth.instance.currentUser!;
  late final _requests = FirebaseFirestore.instance
      .collection('service_requests')
      .where('userId', isEqualTo: _user.uid)
      .snapshots();
  String _type = _types.first;
  DateTime? _date;
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _format(DateTime d) => '${d.day}/${d.month}/${d.year}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _book() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Select a date')));
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance.collection('service_requests').add({
        'userId': _user.uid,
        'name': _user.displayName ?? _user.email,
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
        'type': _type,
        'date': _format(_date!),
        'notes': _notes.text.trim(),
        'status': 'Requested',
        'createdAt': FieldValue.serverTimestamp(),
      });
      _notes.clear();
      messenger.showSnackBar(
        const SnackBar(content: Text('Service booked')),
      );
    } on FirebaseException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message ?? 'Booking failed')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Service Booking')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final type in _types)
                    ChoiceChip(
                      label: Text(type),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _pickDate,
                child: Text(_date == null ? 'Select date' : _format(_date!)),
              ),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (v) => RegExp(r'^[6-9]\d{9}$').hasMatch(v!.trim())
                    ? null
                    : 'Enter a valid 10 digit number',
              ),
              TextFormField(
                controller: _address,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Address'),
                validator: (v) =>
                    v!.trim().length < 10 ? 'Enter full address' : null,
              ),
              TextFormField(
                controller: _notes,
                decoration:
                    const InputDecoration(labelText: 'Problem (optional)'),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton(
                  onPressed: _book,
                  child: const Text('Book Service'),
                ),
              const SizedBox(height: 24),
              const Text(
                'My bookings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              StreamBuilder(
                stream: _requests,
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Text('${snapshot.error}');
                  final docs = snapshot.data?.docs ?? [];
                  return Column(
                    children: [
                      for (final d in docs)
                        ListTile(
                          title: Text('${d['type']}  •  ${d['date']}'),
                          subtitle: Text('${d['status']}'),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
