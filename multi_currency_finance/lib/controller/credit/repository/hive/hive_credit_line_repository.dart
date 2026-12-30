import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/controller/credit/repository/errors/credit_line_not_found_error.dart';
import 'package:multi_currency_finance/controller/credit/repository/hive/hive_credit_line_entities.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/credit_line.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';

class HiveCreditLineRepository extends HiveRepository<CreditLine, CreditLineHiveObject> implements ICreditLineRepository {
  
  static final HiveCreditLineRepository instance = HiveCreditLineRepository._();

  HiveCreditLineRepository._() : super(dbName: 'creditLine', notFoundErrorFactory: () => CreditLineNotFoundError());

  
  @override
  Future<Result<String>> save(CreditLine creditLine) async {
    var box = await Hive.openBox<CreditLineHiveObject>(dbName);

    List<Future<Null>> tasks = [];

    List<CreditLedgerEntryHiveObject> creditLedger = [];
    
    tasks.add(
      Future(() {
        for (final creditEntry in creditLine.creditLedger.ledgerEntries) {
          creditLedger.add(
            CreditLedgerEntryHiveObject(
              concept: creditEntry.concept,
              transactionId: creditEntry.transactionId,
              amount: creditEntry.amount
            )
          );
        }
      })
    );

    List<InterestLedgerEntryHiveObject> interestLedger = [];

    tasks.add(
      Future(() {
        for (final interestEntry in creditLine.interestLedger.ledgerEntries) {
          interestLedger.add(
            InterestLedgerEntryHiveObject(
              date: interestEntry.date, 
              amount: interestEntry.amount
            )
          );
        }
      })
    );

    await Future.wait(tasks);

    try {
      await box.put(
        creditLine.id, 
        CreditLineHiveObject(
          id: creditLine.id, 
          name: creditLine.name, 
          currencyId: creditLine.currencyId,
          closingDay: creditLine.closingDay, 
          dueDay: creditLine.dueDay, 
          creditLedger: creditLedger, 
          interestLedger: interestLedger
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(creditLine.id);
  }

}