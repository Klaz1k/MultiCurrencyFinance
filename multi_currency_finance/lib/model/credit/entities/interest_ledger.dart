import 'package:multi_currency_finance/model/credit/entities/interest_ledger_entry.dart';

class InterestLedger {
  final List<InterestLedgerEntry> _ledgerEntries;

  List<InterestLedgerEntry> get ledgerEntries {
    return _ledgerEntries.toList();
  }

  InterestLedger({required List<InterestLedgerEntry> ledgerEntries}) :
    _ledgerEntries = ledgerEntries;

  double getCurrentBalance() {
    double currentBalance = 0;

    for (final entry in _ledgerEntries) {
      currentBalance += entry.amount;
    }

    return currentBalance;
  }

  InterestLedgerEntry add(InterestLedgerEntry entry) {
    this._ledgerEntries.add(entry);

    return entry;
  }

  ({List<InterestLedgerEntry> payedInterest, double remainder}) reduce(double amount) {
    List<InterestLedgerEntry> returnList = [];
    double remainder = amount;

    while (remainder > 0 && this._ledgerEntries.isNotEmpty) {
      var reduceResponse = this._ledgerEntries[0].reduce(remainder);

      remainder = reduceResponse.remainder;
      returnList.add(reduceResponse.reducedInterest);

      if (this._ledgerEntries[0].amount <= 0) {
        this._ledgerEntries.removeAt(0);
      }
    }
    return (payedInterest: returnList, remainder: remainder);
  }

  bool removeLedgerEntry(InterestLedgerEntry ledgerToRemove) {
    if (this._ledgerEntries.isEmpty) return false;

    final ledgerTail = this._ledgerEntries.removeLast();

    if (ledgerTail.equals(ledgerToRemove)) {
      return true;
    } else {
      final removeResult = removeLedgerEntry(ledgerToRemove);
      this.add(ledgerTail);
      return removeResult;
    }
  }
}