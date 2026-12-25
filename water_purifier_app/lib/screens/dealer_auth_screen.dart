import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/dealer_service.dart';

class DealerAuthScreen extends StatefulWidget {
  const DealerAuthScreen({super.key});

  @override
  State<DealerAuthScreen> createState() => _DealerAuthScreenState();
}

class _DealerAuthScreenState extends State<DealerAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _business = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _business, _phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loading = true);
    try {
      if (_isRegister) {
        await DealerService.register(
          name: _name.text.trim(),
          businessName: _business.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await AuthService.login(_email.text.trim(), _password.text);
      }
      navigator.popUntil((route) => route.isFirst);
    } on FirebaseException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message ?? 'Something went wrong')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    bool hidden = false,
    TextInputType? type,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ValueKey(label),
        controller: controller,
        obscureText: hidden,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  String? _required(String? v) => v!.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final title = _isRegister ? 'Dealer Register' : 'Dealer Login';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isRegister) ...[
                _field(_name, 'Your name', _required),
                _field(_business, 'Business name', _required),
                _field(
                  _phone,
                  'Phone number',
                  (v) => RegExp(r'^[6-9]\d{9}$').hasMatch(v!.trim())
                      ? null
                      : 'Enter a valid 10 digit number',
                  type: TextInputType.phone,
                ),
              ],
              _field(
                _email,
                'Email',
                (v) => v!.contains('@') ? null : 'Enter a valid email',
                type: TextInputType.emailAddress,
              ),
              _field(
                _password,
                'Password',
                (v) => v!.length < 6 ? 'Minimum 6 characters' : null,
                hidden: true,
              ),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else ...[
                FilledButton(onPressed: _submit, child: Text(title)),
                TextButton(
                  onPressed: () => setState(() => _isRegister = !_isRegister),
                  child: Text(_isRegister
                      ? 'Already a dealer? Login'
                      : 'New dealer? Register'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
