import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader/core/utils/date_formatter.dart';
import 'package:news_reader/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
    test('accepts valid emails', () {
      expect(Validators.email('niranjan@example.com'), isNull);
      expect(Validators.email(' a.b+c@mail.co.in '), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects short or weak passwords', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('ab1'), isNotNull);
      expect(Validators.password('abcdefg'), isNotNull);
      expect(Validators.password('1234567'), isNotNull);
    });
    test('accepts letters + numbers with 6+ chars', () {
      expect(Validators.password('abc123'), isNull);
    });
  });

  group('formatPublished', () {
    final now = DateTime(2026, 12, 7, 12);
    test('shows relative time within a day', () {
      expect(formatPublished(DateTime(2026, 12, 7, 10), now: now), '2h ago');
      expect(
        formatPublished(DateTime(2026, 12, 7, 11, 45), now: now),
        '15m ago',
      );
    });
    test('shows a date when older than a day', () {
      expect(formatPublished(DateTime(2026, 12, 4), now: now), '4 Dec 2026');
    });
  });
}
