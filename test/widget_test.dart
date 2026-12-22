import 'package:abc_travels/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('accepts a valid email', () {
      expect(Validators.email('kasun@example.com'), isNull);
    });
    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('kasun@'), isNotNull);
      expect(Validators.email('no-at-sign.com'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('accepts a strong password', () {
      expect(Validators.password('Travel2026'), isNull);
    });
    test('rejects short, letter-only and digit-only passwords', () {
      expect(Validators.password('Ab1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
    });
  });

  group('Validators.amount', () {
    test('accepts positive numbers', () {
      expect(Validators.amount('2500'), isNull);
    });
    test('rejects empty, text, zero and negative', () {
      expect(Validators.amount(''), isNotNull);
      expect(Validators.amount('abc'), isNotNull);
      expect(Validators.amount('0'), isNotNull);
      expect(Validators.amount('-5'), isNotNull);
    });
  });

  test('confirmPassword matches', () {
    expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
    expect(Validators.confirmPassword('abc12345', 'different1'), isNotNull);
  });
}
