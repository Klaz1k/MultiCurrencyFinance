import 'package:multi_currency_finance/model/credit/entities/credit_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger_entry.dart';

class CreditLine {
  final String id;
  String name;
  final String currencyId;
  int closingDay;
  int dueDay;
  final CreditLedger _creditLedger;
  final InterestLedger _interestLedger;

  CreditLedger get creditLedger => CreditLedger(ledgerEntries: _creditLedger.ledgerEntries);
  InterestLedger get interestLedger => InterestLedger(ledgerEntries: _interestLedger.ledgerEntries);

  CreditLine({
    required this.id,
    required this.name,
    required this.currencyId,
    required this.closingDay,
    required this.dueDay,
    required CreditLedger creditLedger,
    required InterestLedger interestLedger
  }) :
    _creditLedger = creditLedger,
    _interestLedger = interestLedger;

  CreditLine clone() {
    return CreditLine(
      id: this.id, 
      name: this.name,
      currencyId: this.currencyId,
      closingDay: this.closingDay, 
      dueDay: this.dueDay, 
      creditLedger: this.creditLedger, 
      interestLedger: this.interestLedger
    );
  }

  double getTotalBalance() => (_creditLedger.getCurrentBalance() + _interestLedger.getCurrentBalance());

  ({List<CreditLedgerEntry> payedCredit, List<InterestLedgerEntry> payedInterest}) payOff(double amount) {
    List<InterestLedgerEntry> payedInterest = [];
    List<CreditLedgerEntry> payedCredit = [];

    var interestReduceResult = this._interestLedger.reduce(amount);
    payedInterest = interestReduceResult.payedInterest;

    if (interestReduceResult.remainder > 0) {
      payedCredit = this._creditLedger.reduce(interestReduceResult.remainder);
    }

    return (payedCredit: payedCredit, payedInterest: payedInterest);
  }

  double takeCredit(String concept, String transactionId, double amount) {
    _creditLedger.add(CreditLedgerEntry(concept: concept, transactionId: transactionId, amount: amount));

    return this.getTotalBalance();
  }

  double addInterest(double amount) {
    _interestLedger.add(InterestLedgerEntry(date: DateTime.now(), amount: amount));

    return _interestLedger.getCurrentBalance();
  }

  bool removeCreditLedgerEntry(String ledgerTransactionId) {
    return _creditLedger.removeLedgerEntry(ledgerTransactionId);
  }
}