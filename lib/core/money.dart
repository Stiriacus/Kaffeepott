/// Geldbeträge werden ausschließlich als ganze Cent (`int`) geführt und
/// berechnet. Diese Hilfsfunktionen formatieren und parsen sie passend zur
/// aktuellen Sprache (`Intl.defaultLocale`, gesetzt von der App).
library;

import 'package:intl/intl.dart';

const currencySymbol = '€';

String _locale(String? locale) => Intl.canonicalizedLocale(locale ?? Intl.getCurrentLocale());

/// Dezimaltrennzeichen der Sprache (`,` für Deutsch, `.` für Englisch).
String decimalSeparator([String? locale]) => NumberFormat.decimalPattern(_locale(locale)).symbols.DECIMAL_SEP;

/// Formatiert Cent als Eurobetrag, z. B. `1250` → `12,50 €` (de) bzw.
/// `€12.50` (en). Mit [signed] erhalten positive Beträge ein `+`.
String formatCents(int cents, {bool signed = false, String? locale}) {
  final format = NumberFormat.currency(locale: _locale(locale), symbol: currencySymbol, decimalDigits: 2);
  // Nur zur Anzeige in double umgewandelt; exakt für alle realistischen Beträge.
  final text = format.format(cents.abs() / 100);
  if (cents < 0) return '-$text';
  if (signed && cents > 0) return '+$text';
  return text;
}

/// Ganze Euro ohne Nachkommastellen, z. B. `+5 €` bzw. `+€5` (Schnelltasten).
String formatWholeEuros(int euros, {bool signed = false, String? locale}) {
  final text = NumberFormat.currency(
    locale: _locale(locale),
    symbol: currencySymbol,
    decimalDigits: 0,
  ).format(euros.abs());
  return '${euros < 0 ? '-' : (signed && euros > 0 ? '+' : '')}$text';
}

/// Betrag ohne Währungssymbol, z. B. für Eingabefelder (`12,50` bzw. `12.50`).
String formatCentsPlain(int cents, {String? locale}) {
  final sep = decimalSeparator(locale);
  final abs = cents.abs();
  return '${cents < 0 ? '-' : ''}${abs ~/ 100}$sep${(abs % 100).toString().padLeft(2, '0')}';
}

/// Parst eine Eingabe wie `20`, `20,5`, `-3,10` oder `1.250,00` (de) bzw.
/// `1,250.00` (en) in Cent. Gibt `null` zurück, wenn sie ungültig ist.
/// Es wird nie mit `double` gerechnet.
int? parseCents(String input, {String? locale}) {
  final sep = decimalSeparator(locale);
  final group = sep == ',' ? '.' : ',';
  var s = input.replaceAll(currencySymbol, '').replaceAll(RegExp(r'\s'), '').trim();
  if (s.isEmpty) return null;
  var negative = false;
  if (s.startsWith('-') || s.startsWith('−')) {
    negative = true;
    s = s.substring(1);
  } else if (s.startsWith('+')) {
    s = s.substring(1);
  }
  s = s.replaceAll(group, '');
  final parts = s.split(sep);
  if (parts.length > 2) return null;
  final euroPart = parts[0].isEmpty ? '0' : parts[0];
  var centPart = parts.length == 2 ? parts[1] : '';
  if (!RegExp(r'^\d+$').hasMatch(euroPart)) return null;
  if (centPart.isNotEmpty && !RegExp(r'^\d{1,2}$').hasMatch(centPart)) return null;
  centPart = centPart.padRight(2, '0');
  final value = int.parse(euroPart) * 100 + int.parse(centPart);
  return negative ? -value : value;
}
