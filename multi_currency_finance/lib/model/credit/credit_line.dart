import 'package:multi_currency_finance/model/credit/entities/credit_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger_entry.dart';

class CreditLine {
  final String id;
  String name;
  final String currencyId;
  DateTime cutoffDate;
  DateTime paymentDate;
  final CreditLedger _creditLedger;
  final InterestLedger _interestLedger;

  CreditLedger get creditLedger => CreditLedger(ledgerEntries: _creditLedger.ledgerEntries);
  InterestLedger get interestLedger => InterestLedger(ledgerEntries: _interestLedger.ledgerEntries);

  CreditLine({
    required this.id,
    required this.name,
    required this.currencyId,
    required this.cutoffDate,
    required this.paymentDate,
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
      cutoffDate: this.cutoffDate, 
      paymentDate: this.paymentDate, 
      creditLedger: this.creditLedger, 
      interestLedger: this.interestLedger
    );
  }

  ({List<CreditLedgerEntry> payedCredit, List<InterestLedgerEntry> payedInterest}) payOff(double amount) {
    List<InterestLedgerEntry> payedInterest = [];
    List<CreditLedgerEntry> payedCredit = [];

    var interestReduceResult = this._interestLedger.reduce(amount);
    payedInterest = interestReduceResult.payedInterest;

    if (interestReduceResult.remainder <= 0) {
      payedCredit = this._creditLedger.reduce(interestReduceResult.remainder);
    }

    return (payedCredit: payedCredit, payedInterest: payedInterest);
  }
}