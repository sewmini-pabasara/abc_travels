import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../core/validators.dart';
import '../../viewmodels/auth_view_model.dart';

/// Lets a signed-in user change their password.
///
/// Security: the current password is required. Firebase re-authenticates
/// the user with it before the new password is accepted.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void initState() {
    super.initState();
    // Rebuild the strength checklist while the user types.
    _new.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<AuthViewModel>();
    final ok = await vm.changePassword(_current.text, _new.text);
    if (!mounted) return;
    if (ok) {
      showSnack(context, 'Password changed successfully');
      Navigator.of(context).pop();
    } else {
      showSnack(context, vm.error ?? 'Could not change the password');
    }
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool hidden,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    TextInputAction action = TextInputAction.next,
  }) =>
      TextFormField(
        controller: controller,
        obscureText: hidden,
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: action,
        onFieldSubmitted: action == TextInputAction.done ? (_) => _submit() : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            tooltip: hidden ? 'Show password' : 'Hide password',
            icon: Icon(hidden
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            onPressed: onToggle,
          ),
        ),
        validator: validator,
      );

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().loading;
    final text = _new.text;

    return Scaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'For your security, enter your current password first.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              _passwordField(
                controller: _current,
                label: 'Current password',
                hidden: _hideCurrent,
                onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
                validator: (v) => Validators.required(v, 'Current password'),
              ),
              const SizedBox(height: 16),
              _passwordField(
                controller: _new,
                label: 'New password',
                hidden: _hideNew,
                onToggle: () => setState(() => _hideNew = !_hideNew),
                validator: (v) => Validators.newPassword(v, _current.text),
              ),
              const SizedBox(height: 10),

              // Live checklist of the password rules.
              _Rule('At least 8 characters', text.length >= 8),
              _Rule('Contains a letter', RegExp(r'[A-Za-z]').hasMatch(text)),
              _Rule('Contains a number', RegExp(r'\d').hasMatch(text)),
              _Rule('Different from the current password',
                  text.isNotEmpty && text != _current.text),
              const SizedBox(height: 16),

              _passwordField(
                controller: _confirm,
                label: 'Confirm new password',
                hidden: _hideConfirm,
                onToggle: () => setState(() => _hideConfirm = !_hideConfirm),
                validator: (v) => Validators.confirmPassword(v, _new.text),
                action: TextInputAction.done,
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: loading ? null : _submit,
                  icon: loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.check_rounded),
                  label: Text(loading ? 'Updating...' : 'Update password'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of the password checklist (green tick when satisfied).
class _Rule extends StatelessWidget {
  final String label;
  final bool ok;
  const _Rule(this.label, this.ok);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      Icon(
        ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
        size: 18,
        color: ok ? const Color(0xFF16A34A) : Colors.grey,
      ),
      const SizedBox(width: 8),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]),
  );
}