import 'package:flutter_test/flutter_test.dart';
import 'package:kaffeepott/core/money.dart';

const nbsp = '\u00a0';

void main() {
  group('Deutsch', () {
    test('formatCents', () {
      expect(formatCents(1250, locale: 'de'), '12,50$nbsp€');
      expect(formatCents(-150, locale: 'de'), '-1,50$nbsp€');
      expect(formatCents(1250, signed: true, locale: 'de'), '+12,50$nbsp€');
      expect(formatCents(0, signed: true, locale: 'de'), '0,00$nbsp€');
      expect(formatCents(5, locale: 'de'), '0,05$nbsp€');
      expect(formatCents(123456789, locale: 'de'), '1.234.567,89$nbsp€');
      expect(formatCentsPlain(-1850, locale: 'de'), '-18,50');
      expect(formatWholeEuros(5, signed: true, locale: 'de'), '+5$nbsp€');
    });

    test('parseCents', () {
      expect(parseCents('20', locale: 'de'), 2000);
      expect(parseCents('20,5', locale: 'de'), 2050);
      expect(parseCents('20,50 €', locale: 'de'), 2050);
      expect(parseCents('-3,10', locale: 'de'), -310);
      expect(parseCents('1.250,00', locale: 'de'), 125000);
      expect(parseCents(',5', locale: 'de'), 50);
      expect(parseCents('', locale: 'de'), isNull);
      expect(parseCents('abc', locale: 'de'), isNull);
      expect(parseCents('1,234', locale: 'de'), isNull);
      expect(parseCents('1,2,3', locale: 'de'), isNull);
    });
  });

  group('English', () {
    test('formatCents', () {
      expect(formatCents(1250, locale: 'en'), '€12.50');
      expect(formatCents(-150, locale: 'en'), '-€1.50');
      expect(formatCents(123456789, locale: 'en'), '€1,234,567.89');
      expect(formatCentsPlain(1850, locale: 'en'), '18.50');
      expect(formatWholeEuros(20, signed: true, locale: 'en'), '+€20');
    });

    test('parseCents', () {
      expect(parseCents('20.5', locale: 'en'), 2050);
      expect(parseCents('€1,250.00', locale: 'en'), 125000);
      expect(parseCents('-3.10', locale: 'en'), -310);
      expect(parseCents('1.2.3', locale: 'en'), isNull);
    });
  });
}
