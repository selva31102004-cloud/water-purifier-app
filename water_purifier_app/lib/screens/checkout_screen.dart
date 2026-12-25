import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import 'location_picker_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _loading = false;

  // Key run command la irundhu varum, code la ezhudha vendaam
  static const _keyId = String.fromEnvironment('RAZORPAY_KEY_ID');
  final _razorpay = Razorpay();
  Map<Product, int> _paidItems = {};
  int _paidTotal = 0;

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _pay() {
    if (!_formKey.currentState!.validate() || cart.items.isEmpty) return;
    if (!_keyId.startsWith('rzp_test_')) {
      _show('Razorpay test key illa. --dart-define kudunga');
      return;
    }
    _paidItems = Map.of(cart.items);
    _paidTotal = cart.total;
    setState(() => _loading = true);
    _razorpay.open({
      'key': _keyId,
      'amount': _paidTotal * 100, // paise
      'currency': 'INR',
      'name': 'Water Purifier Store',
      'prefill': {'contact': _phone.text.trim()},
    });
  }

  void _onError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _loading = false);
    _show('Payment failed or cancelled');
  }

  Future<void> _onSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await OrderService.placeOrder(
        items: _paidItems,
        total: _paidTotal,
        paymentId: response.paymentId ?? '',
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        address: _address.text.trim(),
      );
      cart.clear();
      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Order placed successfully')),
      );
    } on FirebaseException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
              'Paid, but order not saved. ID: ${response.paymentId}. ${e.message}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (v) => v!.trim().isEmpty ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (v) => RegExp(r'^[6-9]\d{9}$').hasMatch(v!.trim())
                    ? null
                    : 'Enter a valid 10 digit number',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _address,
                maxLines: 3,
                decoration:
                    const InputDecoration(labelText: 'Delivery address'),
                validator: (v) =>
                    v!.trim().length < 10 ? 'Enter full address' : null,
              ),
              TextButton.icon(
                icon: const Icon(Icons.map),
                label: const Text('Pick on map'),
                onPressed: () async {
                  final address = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LocationPickerScreen()),
                  );
                  if (address != null) _address.text = address;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Total: ₹${cart.total}',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton(
                  onPressed: _pay,
                  child: Text('Pay ₹${cart.total}'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
