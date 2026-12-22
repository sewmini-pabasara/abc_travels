import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/favourite_view_model.dart';
import '../../viewmodels/profile_view_model.dart';
import '../../viewmodels/theme_view_model.dart';
import '../../viewmodels/trip_view_model.dart';
import 'change_email_screen.dart';
import 'change_password_screen.dart';

/// Profile tab:
/// * photo (add / change / remove), name, email with verified status;
/// * account: edit name, change email;
/// * security: verify email, change password, log out;
/// * preferences: dark mode;
/// * danger zone: delete account.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watching AuthViewModel rebuilds this page after the name is updated.
    final auth = context.watch<AuthViewModel>();
    final profile = context.watch<ProfileViewModel>();
    final user = context.read<AuthService>().currentUser;
    final trips = context.watch<TripViewModel>().trips.length;
    final saved = context.watch<FavouriteViewModel>().ids.length;
    final name = user?.displayName ?? 'Traveller';
    final joined = user?.metadata.creationTime;
    final verified = user?.emailVerified ?? false;
    final themeVm = context.watch<ThemeViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: _ProfileAvatar(
                  name: name,
                  photo: profile.photo,
                  onTap: () => _showPhotoOptions(context),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(name,
                    style: Theme.of(context).textTheme.headlineSmall),
              ),
              // Email with a verified / not verified badge.
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(user?.email ?? ''),
                    _VerifiedBadge(verified: verified),
                  ],
                ),
              ),
              if (joined != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Member since ${formatDate(joined)}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _Stat(label: 'Trips', value: '$trips')),
                Expanded(child: _Stat(label: 'Saved', value: '$saved')),
              ]),

              // Reminder card until the email address is verified.
              if (!verified) ...[
                const SizedBox(height: 12),
                _VerifyEmailCard(
                  onSend: () => _sendVerification(context),
                  onCheck: () => _checkVerified(context),
                ),
              ],

              const _SectionTitle('Account'),
              Card(
                child: Column(children: [
                  ListTile(
                    leading: const Icon(Icons.photo_camera_outlined),
                    title: const Text('Change profile photo'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showPhotoOptions(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Edit name'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _editName(context, name),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.alternate_email_rounded),
                    title: const Text('Change email'),
                    subtitle: Text(user?.email ?? ''),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const ChangeEmailScreen())),
                  ),
                ]),
              ),

              const _SectionTitle('Security'),
              Card(
                child: Column(children: [
                  ListTile(
                    leading: const Icon(Icons.lock_reset_rounded),
                    title: const Text('Change password'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen())),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Log out'),
                    onTap: () => _confirmLogout(context),
                  ),
                ]),
              ),

              const _SectionTitle('Preferences'),
              Card(
                child: SwitchListTile(
                  secondary: Icon(themeVm.isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Saved on this device'),
                  value: themeVm.isDark,
                  onChanged: (_) => themeVm.toggle(),
                ),
              ),

              const _SectionTitle('Danger zone'),
              Card(
                child: ListTile(
                  leading:
                  const Icon(Icons.delete_forever_rounded, color: Colors.red),
                  title: const Text('Delete account',
                      style: TextStyle(color: Colors.red)),
                  subtitle: const Text(
                      'Permanently remove your account, trips and saved places'),
                  onTap: () => _deleteAccount(context),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),

          // Blocks the page while a photo is saved or the account changes.
          if (profile.busy || auth.loading)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0x66000000),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(profile.busy
                              ? profile.busyMessage
                              : 'Please wait...'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ photo

  Future<void> _showPhotoOptions(BuildContext context) async {
    final profile = context.read<ProfileViewModel>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            if (profile.photo != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: Colors.red),
                title: const Text('Remove photo',
                    style: TextStyle(color: Colors.red)),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    final PhotoResult result;
    if (choice == 'remove') {
      result = await profile.removePhoto();
    } else {
      result = await profile.pickPhoto(
          choice == 'camera' ? ImageSource.camera : ImageSource.gallery);
    }
    if (!context.mounted || result.cancelled) return;

    if (result.success) {
      showSnack(context, result.message);
    } else {
      await _showPhotoError(context, result.message);
    }
  }

  /// Clear error dialog when a photo cannot be used (e.g. too large).
  Future<void> _showPhotoError(BuildContext context, String message) async {
    final retry = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.error_outline_rounded,
            color: Colors.red, size: 40),
        title: const Text('Photo not saved'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Try another photo'),
          ),
        ],
      ),
    );
    if (retry == true && context.mounted) await _showPhotoOptions(context);
  }

  // ------------------------------------------------------------ account

  Future<void> _editName(BuildContext context, String current) async {
    final vm = context.read<AuthViewModel>();
    // The dialog owns and disposes its own controller (see _EditNameDialog).
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(current: current),
    );
    if (name == null) return;
    final ok = await vm.updateName(name);
    if (!context.mounted) return;
    showSnack(context, ok ? 'Name updated' : (vm.error ?? 'Update failed'));
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final vm = context.read<AuthViewModel>();
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (password == null) return;

    final ok = await vm.deleteAccount(password);
    // On success the user is signed out automatically and the app returns
    // to the welcome screen, so there is nothing more to do here.
    if (!ok && context.mounted) {
      showSnack(context, vm.error ?? 'Could not delete the account');
    }
  }

  // ------------------------------------------------------------ email

  Future<void> _sendVerification(BuildContext context) async {
    final vm = context.read<AuthViewModel>();
    final email = context.read<AuthService>().currentUser?.email ?? 'your email';
    final ok = await vm.sendEmailVerification();
    if (!context.mounted) return;
    showSnack(
      context,
      ok
          ? 'Verification link sent to $email. Check your inbox (and spam).'
          : (vm.error ?? 'Could not send the link'),
    );
  }

  Future<void> _checkVerified(BuildContext context) async {
    final vm = context.read<AuthViewModel>();
    final verified = await vm.refreshEmailVerified();
    if (!context.mounted) return;
    showSnack(
      context,
      verified
          ? 'Email verified. Thank you!'
          : (vm.error ?? 'Not verified yet. Open the link in your email first.'),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final vm = context.read<AuthViewModel>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (ok == true) await vm.logout();
  }
}

/// Round profile picture with a small camera button.
/// Shows the photo if there is one, otherwise the first letter of the name.
class _ProfileAvatar extends StatelessWidget {
  final String name;
  final Uint8List? photo;
  final VoidCallback onTap;

  const _ProfileAvatar({
    required this.name,
    required this.photo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Change profile photo',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: scheme.primaryContainer,
              backgroundImage: photo != null ? MemoryImage(photo!) : null,
              child: photo == null
                  ? Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: TextStyle(
                    fontSize: 40, color: scheme.onPrimaryContainer),
              )
                  : null,
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 3),
                ),
                child: Icon(Icons.photo_camera_rounded,
                    size: 18, color: scheme.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small green "Verified" or amber "Not verified" pill next to the email.
class _VerifiedBadge extends StatelessWidget {
  final bool verified;
  const _VerifiedBadge({required this.verified});

  @override
  Widget build(BuildContext context) {
    final color = verified ? const Color(0xFF16A34A) : const Color(0xFFD97706);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(verified ? Icons.verified_rounded : Icons.error_outline_rounded,
              size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            verified ? 'Verified' : 'Not verified',
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Card asking the user to verify their email address.
class _VerifyEmailCard extends StatelessWidget {
  final VoidCallback onSend;
  final VoidCallback onCheck;
  const _VerifyEmailCard({required this.onSend, required this.onCheck});

  @override
  Widget build(BuildContext context) {
    const amber = Color(0xFFD97706);
    return Card(
      color: amber.withAlpha(25),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Icon(Icons.mark_email_unread_rounded, color: amber),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Verify your email',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            const Text(
              'A verified email helps you recover your account if you '
                  'forget your password.',
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: onSend,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Send link'),
                ),
                TextButton.icon(
                  onPressed: onCheck,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text("I've verified"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
    child: Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
        Text(label),
      ]),
    ),
  );
}

/// Asks for the password before permanently deleting the account.
/// Returns the password, or null if the user cancels.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _hide = true;
  bool _understood = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _delete() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    icon: const Icon(Icons.warning_amber_rounded,
        color: Colors.red, size: 40),
    title: const Text('Delete account?'),
    // Full dialog width so the checkbox row lays out correctly.
    content: SizedBox(
      width: double.maxFinite,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This permanently deletes your account, profile photo, '
                    'trips, budgets and saved places. This cannot be undone.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _hide,
                decoration: InputDecoration(
                  labelText: 'Enter your password',
                  suffixIcon: IconButton(
                    icon: Icon(_hide
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: (v) => Validators.required(v, 'Password'),
              ),
              CheckboxListTile(
                value: _understood,
                onChanged: (v) => setState(() => _understood = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('I understand this cannot be undone'),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: Colors.red),
        // Disabled until the user ticks the checkbox.
        onPressed: _understood ? _delete : null,
        child: const Text('Delete'),
      ),
    ],
  );
}

/// Dialog for editing the display name. Returns the new name, or null.
///
/// The controller is created and disposed inside this widget's State, so it
/// is only disposed after the dialog's closing animation has finished
/// (disposing it right after showDialog returned caused a red error screen).
class _EditNameDialog extends StatefulWidget {
  final String current;
  const _EditNameDialog({required this.current});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
  TextEditingController(text: widget.current);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit name'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        validator: (v) => Validators.required(v, 'Name'),
        onFieldSubmitted: (_) => _save(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}