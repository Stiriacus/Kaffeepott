import 'package:flutter_test/flutter_test.dart';
import 'package:kaffeepott/core/money.dart';

void main() {
  test('formatCents', () {
    expect(formatCents(1250), '12,50 €');
    expect(formatCents(-150), '-1,50 €');
    expect(formatCents(1250, signed: true), '+12,50 €');
    expect(formatCents(0, signed: true), '0,00 €');
    expect(formatCents(5), '0,05 €');
    expect(formatCents(123456789), '1.234.567,89 €');
  });

  test('parseCents', () {
    expect(parseCents('20'), 2000);
    expect(parseCents('20,5'), 2050);
    expect(parseCents('20,50 €'), 2050);
    expect(parseCents('-3,10'), -310);
    expect(parseCents('1.250,00'), 125000);
    expect(parseCents(',5'), 50);
    expect(parseCents(''), isNull);
    expect(parseCents('abc'), isNull);
    expect(parseCents('1,234'), isNull);
    expect(parseCents('1,2,3'), isNull);
  });
}
