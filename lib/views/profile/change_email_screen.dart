import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';
import '../../viewmodels/auth_view_model.dart';

/// Lets a signed-in user change their login email.
///
/// Security:
/// * the current password is required (Firebase re-authenticates first);
/// * the email only changes after the user clicks the link Firebase sends to
///   the NEW address, so a typo can never lock them out of their account.
class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(String? currentEmail) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<AuthViewModel>();
    final newEmail = _email.text.trim();
    final ok = await vm.changeEmail(_password.text, newEmail);
    if (!mounted) return;
    if (!ok) {
      showSnack(context, vm.error ?? 'Could not change the email');
      return;
    }

    // Explain the next step clearly, then go back to the profile.
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.mark_email_read_rounded,
            color: Color(0xFF16A34A), size: 40),
        title: const Text('Check your inbox'),
        content: Text(
          'We sent a confirmation link to $newEmail.\n\n'
              'Open it to finish the change. After that, please log in again '
              'with your new email. Until then, keep using ${currentEmail ?? 'your current email'}.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().loading;
    final currentEmail = context.read<AuthService>().currentUser?.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Change email')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Current email, read-only
              Card(
                child: ListTile(
                  leading: const Icon(Icons.alternate_email_rounded),
                  title: const Text('Current email'),
                  subtitle: Text(currentEmail ?? '-'),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'New email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) => Validators.newEmail(v, currentEmail),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _hide,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(currentEmail),
                decoration: InputDecoration(
                  labelText: 'Current password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _hide ? 'Show password' : 'Hide password',
                    icon: Icon(_hide
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: (v) => Validators.required(v, 'Password'),
              ),
              const SizedBox(height: 16),

              // How it works
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'We will email a confirmation link to your new '
                            'address. Your email changes only after you open '
                            'that link.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: loading ? null : () => _submit(currentEmail),
                  icon: loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.send_rounded),
                  label: Text(loading ? 'Sending...' : 'Send confirmation link'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}