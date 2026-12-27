class Member {
  const Member({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.shortName,
    this.favoriteBeverageId,
    this.active = true,
    this.archived = false,
    required this.createdAt,
  });

  final int id;
  final String firstName;
  final String lastName;

  /// Optionales Kürzel. Ohne Angabe werden die Initialen verwendet.
  final String? shortName;
  final int? favoriteBeverageId;

  /// Inaktive Mitglieder (Urlaub, ausgeschieden) erscheinen nicht in der
  /// Strichliste, ihre Historie bleibt erhalten.
  final bool active;

  /// Archivierte Mitglieder sind „gelöscht“, ihre Buchungen bleiben im Ledger.
  final bool archived;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final s = shortName?.trim();
    if (s != null && s.isNotEmpty) return s.toUpperCase();
    final f = firstName.trim().isEmpty ? '' : firstName.trim()[0];
    final l = lastName.trim().isEmpty ? '' : lastName.trim()[0];
    return '$f$l'.toUpperCase();
  }
}

/// Mitglied mit aus dem Ledger berechneten Kennzahlen.
class MemberSummary {
  const MemberSummary({
    required this.member,
    required this.balanceCents,
    required this.todayCount,
    required this.monthCount,
    required this.totalCount,
  });

  final Member member;
  final int balanceCents;
  final int todayCount;
  final int monthCount;
  final int totalCount;
}
