/// Reusable form validators. Each returns an error message or null when valid.
class Validators {
  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    return re.hasMatch(v.trim()) ? null : 'Enter a valid email address';
  }

  /// At least 8 characters with a letter and a digit.
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v)) return 'Include at least one letter';
    if (!RegExp(r'\d').hasMatch(v)) return 'Include at least one number';
    return null;
  }

  /// New email: a valid address that is different from the current one.
  static String? newEmail(String? v, String? current) {
    final basic = email(v);
    if (basic != null) return basic;
    return v!.trim().toLowerCase() == (current ?? '').toLowerCase()
        ? 'This is already your email'
        : null;
  }

  /// New password: same rules as [password] and must differ from the old one.
  static String? newPassword(String? v, String current) {
    final basic = password(v);
    if (basic != null) return basic;
    return v == current ? 'New password must be different' : null;
  }

  static String? confirmPassword(String? v, String original) =>
      v == original ? null : 'Passwords do not match';

  /// Positive number (used for budget and expense amounts).
  static String? amount(String? v) {
    if (v == null || v.trim().isEmpty) return 'Amount is required';
    final n = double.tryParse(v.trim());
    if (n == null) return 'Enter a valid number';
    if (n <= 0) return 'Amount must be greater than 0';
    return null;
  }
}