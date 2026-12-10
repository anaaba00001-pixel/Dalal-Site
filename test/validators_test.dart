import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wise/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('accepts a normal email and rejects malformed or oversized values', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      final oversized = '${List.filled(250, 'a').join()}@x.com';
      expect(Validators.email(oversized), isNotNull);
    });

    test('password requires length, mixed case and a number', () {
      expect(Validators.password('Dalal2026'), isNull);
      expect(Validators.password('short1A'), isNotNull);
      expect(Validators.password('alllowercase1'), isNotNull);
      expect(Validators.password('NoNumbersHere'), isNotNull);
    });

    test('name and confirmation enforce their limits', () {
      expect(Validators.name('دلال'), isNull);
      expect(Validators.name('x'), isNotNull);
      expect(Validators.confirmPassword('Dalal2026', 'Dalal2026'), isNull);
      expect(Validators.confirmPassword('different', 'Dalal2026'), isNotNull);
    });
  });
}
