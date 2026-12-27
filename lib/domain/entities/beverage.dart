class Beverage {
  const Beverage({
    required this.id,
    required this.name,
    required this.priceCents,
    this.icon = 'coffee',
    this.sortOrder = 0,
    this.active = true,
  });

  final int id;
  final String name;
  final int priceCents;

  /// Schlüssel eines Icons aus `BeverageIcons` (Präsentationsschicht).
  final String icon;
  final int sortOrder;

  /// Entfernte Getränke werden nur deaktiviert, damit die Historie lesbar
  /// bleibt.
  final bool active;
}
