import 'package:multi_currency_finance/model/credit/entities/credit_ledger_entry.dart';

class CreditLedger {
  final List<CreditLedgerEntry> _ledgerEntries;

  List<CreditLedgerEntry> get ledgerEntries {
    return _ledgerEntries.toList();
  }

  CreditLedger({required List<CreditLedgerEntry> ledgerEntries}) :
    _ledgerEntries = ledgerEntries;

  double getCurrentBalance() {
    double currentBalance = 0;

    for (final entry in _ledgerEntries) {
      currentBalance += entry.amount;
    }

    return currentBalance;
  }

  CreditLedgerEntry add(CreditLedgerEntry entry) {
    this._ledgerEntries.add(entry);

    return entry;
  }

  List<CreditLedgerEntry> reduce(double amount) {
    List<CreditLedgerEntry> returnList = [];
    double remainder = amount;

    while (remainder > 0 && this._ledgerEntries.isNotEmpty) {
      var reduceResponse = this._ledgerEntries[0].reduce(remainder);

      remainder = reduceResponse.remainder;
      returnList.add(reduceResponse.reducedCredit);

      if (this._ledgerEntries[0].amount <= 0) {
        this._ledgerEntries.removeAt(0);
      }
    }
    return returnList;
  }

  bool removeLedgerEntry(String ledgerTransactionId) {
    if (this._ledgerEntries.isEmpty) return false;

    final ledgerTail = this._ledgerEntries.removeLast();

    if (ledgerTail.transactionId == ledgerTransactionId) {
      return true;
    } else {
      final removeResult = removeLedgerEntry(ledgerTransactionId);
      this.add(ledgerTail);
      return removeResult;
    }
  }
}