import '../entities/ledger_entry.dart';
import '../repositories/repositories.dart';

class BookingException implements Exception {
  BookingException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Bucht ein Getränk für ein Mitglied (negativer Betrag in Höhe des Preises).
class BookBeverage {
  BookBeverage(this._members, this._beverages, this._ledger);
  final MemberRepository _members;
  final BeverageRepository _beverages;
  final LedgerRepository _ledger;

  Future<LedgerEntry> call({required int memberId, required int beverageId, DateTime? at}) async {
    final member = await _members.findById(memberId);
    if (member == null || member.archived) {
      throw BookingException('Mitglied nicht gefunden');
    }
    if (!member.active) throw BookingException('${member.fullName} ist inaktiv');
    final beverage = await _beverages.findById(beverageId);
    if (beverage == null || !beverage.active) {
      throw BookingException('Getränk nicht verfügbar');
    }
    return _ledger.append(
      memberId: memberId,
      amountCents: -beverage.priceCents,
      type: EntryType.purchase,
      beverageId: beverage.id,
      beverageName: beverage.name,
      at: at,
    );
  }
}

/// Storniert eine Buchung per Gegenbuchung (Undo-Banner).
class ReverseEntry {
  ReverseEntry(this._ledger);
  final LedgerRepository _ledger;

  Future<LedgerEntry?> call(int entryId, {DateTime? at}) async {
    final entry = await _ledger.findById(entryId);
    if (entry == null) throw BookingException('Buchung nicht gefunden');
    if (entry.type == EntryType.reversal) {
      throw BookingException('Ein Storno kann nicht storniert werden');
    }
    return _ledger.reverse(entry, at: at);
  }
}

/// Storniert die letzte offene Getränkebuchung eines Mitglieds („−“-Button).
class ReverseLastPurchase {
  ReverseLastPurchase(this._ledger);
  final LedgerRepository _ledger;

  Future<LedgerEntry?> call(int memberId, {DateTime? at}) async {
    final last = await _ledger.lastOpenPurchase(memberId);
    if (last == null) return null;
    return _ledger.reverse(last, at: at);
  }
}

/// Bareinzahlung (immer positiv).
class DepositMoney {
  DepositMoney(this._ledger);
  final LedgerRepository _ledger;

  Future<LedgerEntry> call({required int memberId, required int amountCents, String? note, DateTime? at}) {
    if (amountCents <= 0) {
      throw BookingException('Einzahlungen müssen größer als 0 sein');
    }
    return _ledger.append(
      memberId: memberId,
      amountCents: amountCents,
      type: EntryType.deposit,
      note: note,
      at: at,
    );
  }
}

/// Korrektur oder Auszahlung (Vorzeichen frei, aber ≠ 0).
class CorrectBalance {
  CorrectBalance(this._ledger);
  final LedgerRepository _ledger;

  Future<LedgerEntry> call({required int memberId, required int amountCents, String? note, DateTime? at}) {
    if (amountCents == 0) throw BookingException('Betrag darf nicht 0 sein');
    return _ledger.append(
      memberId: memberId,
      amountCents: amountCents,
      type: EntryType.correction,
      note: note,
      at: at,
    );
  }
}

/// Legt ein Mitglied an und bucht optional ein Startguthaben.
class CreateMember {
  CreateMember(this._members, this._ledger);
  final MemberRepository _members;
  final LedgerRepository _ledger;

  Future<int> call({
    required String firstName,
    required String lastName,
    String? shortName,
    int openingBalanceCents = 0,
    int? favoriteBeverageId,
    bool active = true,
  }) async {
    if (firstName.trim().isEmpty && lastName.trim().isEmpty) {
      throw BookingException('Bitte einen Namen angeben');
    }
    final id = await _members.insert(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      shortName: (shortName?.trim().isEmpty ?? true) ? null : shortName!.trim(),
      favoriteBeverageId: favoriteBeverageId,
      active: active,
    );
    if (openingBalanceCents != 0) {
      await _ledger.append(memberId: id, amountCents: openingBalanceCents, type: EntryType.opening);
    }
    return id;
  }
}

/// Entfernt ein Mitglied: ohne Buchungen endgültig, sonst archiviert
/// (Historie bleibt im Ledger). Liefert `true`, wenn archiviert wurde.
class RemoveMember {
  RemoveMember(this._members);
  final MemberRepository _members;

  Future<bool> call(int memberId) async {
    if (await _members.hasEntries(memberId)) {
      await _members.archive(memberId);
      return true;
    }
    await _members.delete(memberId);
    return false;
  }
}
