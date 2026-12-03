import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: app.userEmail);
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_form.currentState!.validate()) return;
    app.userEmail = _email.text.trim();
    app.tab = 0;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: MaxWidth(
              width: 440,
              child: Form(
                key: _form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(20)),
                      child: const Icon(Icons.handshake_outlined, color: Colors.white, size: 38),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('BorrowMate',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('Share, borrow, and buy with neighbors nearby',
                      textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey)),
                  const SizedBox(height: 36),
                  const Text('Email', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail_outline), hintText: 'you@example.com'),
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Text('Password', style: TextStyle(fontWeight: FontWeight.w500)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => toast(context, 'A reset link would be sent to your email.'),
                      child: const Text('Forgot password?',
                          style: TextStyle(color: AppColors.darkTeal, fontSize: 13)),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _password,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      hintText: 'Enter your password',
                      suffixIcon: IconButton(
                        icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.length < 4) ? 'Password must be at least 4 characters' : null,
                    onFieldSubmitted: (_) => _login(),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: _login, child: const Text('Log in')),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('or', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      app.tab = 0;
                      Navigator.pushReplacement(
                          context, MaterialPageRoute(builder: (_) => const MainShell()));
                    },
                    icon: const Text('G',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Color(0xFF4285F4))),
                    label: const Text('Continue with Google'),
                  ),
                  const SizedBox(height: 32),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('New to BorrowMate? ', style: TextStyle(color: AppColors.grey)),
                    GestureDetector(
                      onTap: () => toast(context, 'Sign up will be added in the next version.'),
                      child: const Text('Create account',
                          style: TextStyle(color: AppColors.darkTeal, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
