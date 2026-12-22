// Unit tests for the password rules used by registration and
// the Change password screen.
// Run with:  flutter test test/validators_test.dart

import 'package:abc_travels/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.password', () {
    test('rejects short, letter-only and number-only passwords', () {
      expect(Validators.password('ab1'), 'Use at least 8 characters');
      expect(Validators.password('abcdefgh'), 'Include at least one number');
      expect(Validators.password('12345678'), 'Include at least one letter');
    });

    test('accepts a valid password', () {
      expect(Validators.password('travel2026'), isNull);
    });
  });

  group('Validators.newPassword', () {
    test('must be different from the current password', () {
      expect(Validators.newPassword('travel2026', 'travel2026'),
          'New password must be different');
    });

    test('still applies the normal password rules', () {
      expect(Validators.newPassword('short1', 'travel2026'),
          'Use at least 8 characters');
    });

    test('accepts a valid, different password', () {
      expect(Validators.newPassword('Lanka2027', 'travel2026'), isNull);
    });
  });

  group('Validators.newEmail', () {
    test('rejects the current email (any letter case)', () {
      expect(Validators.newEmail('Sewmi@Mail.com', 'sewmi@mail.com'),
          'This is already your email');
    });

    test('rejects an invalid address', () {
      expect(Validators.newEmail('sewmi@', 'sewmi@mail.com'),
          'Enter a valid email address');
    });

    test('accepts a new valid address', () {
      expect(Validators.newEmail('new@mail.com', 'sewmi@mail.com'), isNull);
    });
  });

  test('confirmPassword must match', () {
    expect(Validators.confirmPassword('abc', 'abd'), 'Passwords do not match');
    expect(Validators.confirmPassword('abc', 'abc'), isNull);
  });
}