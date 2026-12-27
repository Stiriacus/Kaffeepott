/// Geldbeträge werden ausschließlich als ganze Cent (`int`) geführt.
/// Diese Hilfsfunktionen formatieren und parsen sie für die Anzeige.
library;

/// Formatiert Cent als deutschen Eurobetrag, z. B. `1250` → `12,50 €`.
/// Mit [signed] wird bei positiven Beträgen ein `+` vorangestellt.
String formatCents(int cents, {bool signed = false}) {
  final negative = cents < 0;
  final abs = cents.abs();
  final euros = abs ~/ 100;
  final rest = (abs % 100).toString().padLeft(2, '0');
  final grouped = _groupThousands(euros.toString());
  final sign = negative ? '-' : (signed && cents > 0 ? '+' : '');
  return '$sign$grouped,$rest €';
}

String _groupThousands(String digits) {
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return buf.toString();
}

/// Parst eine deutsche Eingabe wie `20`, `20,5`, `20,50`, `-3,10` oder
/// `1.250,00` in Cent. Gibt `null` zurück, wenn die Eingabe ungültig ist.
/// Es wird nie mit `double` gerechnet.
int? parseCents(String input) {
  var s = input.replaceAll('€', '').replaceAll(' ', '').trim();
  if (s.isEmpty) return null;
  var negative = false;
  if (s.startsWith('-')) {
    negative = true;
    s = s.substring(1);
  } else if (s.startsWith('+')) {
    s = s.substring(1);
  }
  s = s.replaceAll('.', '');
  final parts = s.split(',');
  if (parts.length > 2) return null;
  final euroPart = parts[0].isEmpty ? '0' : parts[0];
  var centPart = parts.length == 2 ? parts[1] : '';
  if (!RegExp(r'^\d+$').hasMatch(euroPart)) return null;
  if (centPart.isNotEmpty && !RegExp(r'^\d{1,2}$').hasMatch(centPart)) {
    return null;
  }
  centPart = centPart.padRight(2, '0');
  final value = int.parse(euroPart) * 100 + int.parse(centPart);
  return negative ? -value : value;
}
