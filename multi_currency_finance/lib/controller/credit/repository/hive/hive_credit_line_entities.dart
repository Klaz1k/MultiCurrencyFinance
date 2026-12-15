
import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_type_constants.dart';
import 'package:multi_currency_finance/model/common/domain-convertible/domain_convertible.interface.dart';
import 'package:multi_currency_finance/model/credit/credit_line.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger_entry.dart';


part 'hive_credit_line_entities.g.dart';

@HiveType(typeId: HiveId.CreditLine)
class CreditLineHiveObject extends HiveObject implements DomainConvertible<CreditLine>{
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String currencyId;

  @HiveField(3)
  final int closingDay;

  @HiveField(4)
  final int dueDay;

  @HiveField(5)
  final List<CreditLedgerEntryHiveObject> creditLedger;

  @HiveField(6)
  final List<InterestLedgerEntryHiveObject> interestLedger;

  CreditLineHiveObject({
    required this.id,
    required this.name,
    required this.currencyId,
    required this.closingDay,
    required this.dueDay,
    required this.creditLedger,
    required this.interestLedger
  });

  @override
  CreditLine toDomain() {
    return CreditLine(
      id: this.id, 
      name: this.name, 
      currencyId: this.currencyId,
      closingDay: this.closingDay, 
      dueDay: this.dueDay, 
      creditLedger: CreditLedger(ledgerEntries: this.creditLedger.map((entry) => entry.toDomain()).toList()), 
      interestLedger: InterestLedger(ledgerEntries: this.interestLedger.map((entry) => entry.toDomain()).toList())
    );
  }
}

@HiveType(typeId: HiveId.CreditLedgerEntry)
class CreditLedgerEntryHiveObject extends HiveObject implements DomainConvertible<CreditLedgerEntry> {
  @HiveField(0)
  final String concept;

  @HiveField(1)
  final String transactionId;

  @HiveField(2)
  final double amount;

  CreditLedgerEntryHiveObject({
    required this.concept,
    required this.transactionId,
    required this.amount
  });

  @override
  CreditLedgerEntry toDomain() {
    return CreditLedgerEntry(concept: this.concept, transactionId: this.transactionId, amount: this.amount);
  }
}

@HiveType(typeId: HiveId.InterestLedgerEntry)
class InterestLedgerEntryHiveObject extends HiveObject implements DomainConvertible<InterestLedgerEntry> {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final double amount;

  InterestLedgerEntryHiveObject({
    required this.date,
    required this.amount
  });

  @override
  InterestLedgerEntry toDomain() {
    return InterestLedgerEntry(date: this.date, amount: this.amount);
  }
}