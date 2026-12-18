import 'package:flutter/material.dart';

import 'doctors_screen.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../contract/services.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _busy = false;

  Future<void> _submit({required bool register}) async {

    final auth = ServiceScope.of(context).auth;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      register
          ? await auth.register(email, password)
          : await auth.signIn(email, password);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DoctorsScreen()),
      );

    } on AuthFailure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ServiceScope.of(context).auth.currentEmail != null) {
      return const DoctorsScreen();
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            SizedBox(height: 48),
            Icon(Icons.local_hospital, size: 80, color: teal),
            SizedBox(height: 16),
            Text(
              'MediBook',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: teal,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Student ID: 22p0064',
              textAlign: TextAlign.center,
              style: secondaryStyle,
            ),
            SizedBox(height: 32),
            TextFormField(
              key: K.email,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              key: K.password,
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              key: K.signIn,
              onPressed: _busy ? null : () => _submit(register: false),
              child: const Text('Sign in'),
            ),
            SizedBox(height: 8),
            OutlinedButton(
              key: K.register,
              onPressed: _busy ? null : () => _submit(register: true),
              child: const Text('Create account'),
            ),
            if (_error != null) ...[
              SizedBox(height: 16),
              Text(
                _error!,
                key: K.loginError,
                textAlign: TextAlign.center,
                style: errorStyle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
