import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../core/validators.dart';
import '../../viewmodels/auth_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Colours taken from the ABC Travels logo
  static const Color _blue = Color(0xFF046CB8);
  static const Color _lightBlue = Color(0xFF0A84FF);
  static const Color _navy = Color(0xFF1B1446);
  static const Color _orange = Color(0xFFF59E0B);
  static const Color _purple = Color(0xFF7C3AED);
  static const Color _green = Color(0xFF10B981);

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();
    final ok = await vm.register(
        _name.text.trim(), _email.text.trim(), _password.text);
    if (!mounted) return;
    if (ok) {
      // AuthGate switches to the home screen; remove this page from the stack.
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      showSnack(context, vm.error ?? 'Registration failed');
    }
  }

  // Coloured icon inside a soft rounded square
  Widget _fieldIcon(IconData icon, Color color, Color tint) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Container(
        width: 36,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  InputDecoration _decoration({
    required String label,
    required Widget prefix,
    Widget? suffix,
    String? helper,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );

    return InputDecoration(
      labelText: label,
      helperText: helper,
      helperStyle: const TextStyle(color: Colors.black54, fontSize: 12),
      labelStyle: const TextStyle(color: Colors.black54),
      floatingLabelStyle:
      const TextStyle(color: _blue, fontWeight: FontWeight.w600),
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      enabledBorder: border(const Color(0xFFD9E4F2)),
      focusedBorder: border(_blue, 1.8),
      errorBorder: border(Colors.red.shade400),
      focusedErrorBorder: border(Colors.red.shade400, 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().loading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: _blue, // back arrow colour
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFE6F1FF)],
          ),
        ),
        child: Stack(
          children: [
            // Soft decorative circles
            Positioned(
              top: -70,
              right: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x1A0A84FF),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -70,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x14046CB8),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Logo
                        Image.asset(
                          'assets/images/logo.png',
                          height: 90,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.travel_explore,
                            size: 64,
                            color: _blue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Create account',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Plan your Sri Lanka trips, online or offline',
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 24),

                        // Full name
                        TextFormField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          decoration: _decoration(
                            label: 'Full name',
                            prefix: _fieldIcon(Icons.person_rounded, _purple,
                                const Color(0x1A7C3AED)),
                          ),
                          validator: (v) => Validators.required(v, 'Name'),
                        ),
                        const SizedBox(height: 16),

                        // Email
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _decoration(
                            label: 'Email',
                            prefix: _fieldIcon(Icons.email_rounded, _blue,
                                const Color(0x1A046CB8)),
                          ),
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 16),

                        // Password
                        TextFormField(
                          controller: _password,
                          obscureText: _hide,
                          decoration: _decoration(
                            label: 'Password',
                            helper: '8+ characters, with a letter and a number',
                            prefix: _fieldIcon(Icons.lock_rounded, _orange,
                                const Color(0x1FF59E0B)),
                            suffix: IconButton(
                              icon: Icon(
                                _hide
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                                color: _lightBlue,
                              ),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                          validator: Validators.password,
                        ),
                        const SizedBox(height: 16),

                        // Confirm password
                        TextFormField(
                          controller: _confirm,
                          obscureText: _hide,
                          decoration: _decoration(
                            label: 'Confirm password',
                            prefix: _fieldIcon(
                                Icons.verified_user_rounded,
                                _green,
                                const Color(0x1F10B981)),
                          ),
                          validator: (v) =>
                              Validators.confirmPassword(v, _password.text),
                        ),
                        const SizedBox(height: 28),

                        // Create account button (blue gradient)
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: loading
                                    ? const [Color(0xFF7FB6E0), Color(0xFF7FB6E0)]
                                    : const [_lightBlue, _blue],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40046CB8),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                disabledBackgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                disabledForegroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: loading
                                  ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                                  : const Text(
                                'Create account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text.rich(
                            TextSpan(
                              text: 'Already have an account? ',
                              style: TextStyle(color: Colors.black54),
                              children: [
                                TextSpan(
                                  text: 'Log in',
                                  style: TextStyle(
                                    color: _blue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}