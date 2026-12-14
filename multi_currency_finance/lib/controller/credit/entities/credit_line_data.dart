import 'package:multi_currency_finance/model/credit/entities/credit_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger.dart';

class CreditLineData {
  final String id;
  final String name;
  final String currencySymbol;
  final DateTime cutoffDate;
  final DateTime paymentDate;
  final CreditLedger creditLedger;
  final InterestLedger interestLedger;

  CreditLineData({
    required this.id,
    required this.name,
    required this.currencySymbol,
    required this.cutoffDate,
    required this.paymentDate,
    required this.creditLedger,
    required this.interestLedger
  });
}