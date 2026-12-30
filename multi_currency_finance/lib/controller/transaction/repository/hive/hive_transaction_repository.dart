import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/account/repository/hive/hive_account_entities.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/controller/transaction/repository/hive/hive_transaction_entities.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/controller/transaction/repository/errors/transaction_not_found_error.dart';
import 'package:multi_currency_finance/model/transaction/repository/transaction_repository.interface.dart';
import 'package:multi_currency_finance/model/transaction/transaction.dart';

class HiveTransactionRepository extends HiveRepository<Transaction, TransactionHiveObject> implements ITransactionRepository {
  static final HiveTransactionRepository instance = HiveTransactionRepository._();

  HiveTransactionRepository._() : super(dbName: 'transactions', notFoundErrorFactory: () => TransactionNotFoundError());

  final creditPaymentTabDbName = "creditPaymentTabs";

  @override
  Future<Result<List<Transaction>>> findAll(int? page, int? perPage) async {
    final box = await Hive.openBox<TransactionHiveObject>(dbName);
    final List<Transaction> transactions = [];
    final sortedValues = box.values.toList();
    sortedValues.sort((a, b) => b.date.compareTo(a.date));

    if (page == null || perPage == null) {
      for (final hiveTransaction in sortedValues) {
        transactions.add(hiveTransaction.toDomain());
      }
      return Result.success(transactions);
    }
    

    for (final hiveTransaction in sortedValues.skip(page*perPage).take(perPage)) {
      transactions.add(hiveTransaction.toDomain());
    }

    return Result.success(transactions);
  }

  @override
  Future<Result<List<Transaction>>> findByDate(int monthAsNumber, int year, int? page, int? perPage) async {
    final box = await Hive.openBox<TransactionHiveObject>(dbName);
    final List<Transaction> transactions = [];

    final sortedValues = box.values.where((value) => ((value.date.month == monthAsNumber) && (value.date.year == year))).toList();
    sortedValues.sort((a, b) => b.date.compareTo(a.date));

    if (page == null || perPage == null) {
      for (final hiveTransaction in sortedValues) {
        transactions.add(hiveTransaction.toDomain());
      }
      return Result.success(transactions);
    }
    

    for (final hiveTransaction in sortedValues.skip(page*perPage).take(perPage)) {
      transactions.add(hiveTransaction.toDomain());
    }

    return Result.success(transactions);
  }

  @override
  Future<Result<List<Transaction>>> findByCategoryAndDate(String? categoryId, int monthAsNumber, int year) async {
    final box = await Hive.openBox<TransactionHiveObject>(dbName);

    final List<Transaction> transactions = box.values.where(
      (value) => ((value.categoryId == categoryId) && (value.date.month == monthAsNumber) && (value.date.year == year)) 
    ).map(
      (hiveEntity) => hiveEntity.toDomain()
    ).toList();

    return Result.success(transactions);
  }

  @override
  Future<Result<Map<String, List<Transaction>>>> findExpensesByDateGroupedByCategory(int monthAsNumber, int year) async {
    final box = await Hive.openBox<TransactionHiveObject>(dbName);

    final Map<String, List<Transaction>> groupedTransactions = {};
    groupedTransactions[""] = [];

    for (final transaction in box.values.where((value) => ((value.transactionType == TransactionTypeHiveObject.Withdrawal) && (value.date.month == monthAsNumber) && (value.date.year == year)))) {
      if (transaction.categoryId == null) {
        groupedTransactions[""]!.add(transaction.toDomain());

        continue;
      }

      if (!groupedTransactions.containsKey(transaction.categoryId)) {
        groupedTransactions[transaction.categoryId!] = [transaction.toDomain()];

      } else {
        groupedTransactions[transaction.categoryId!]!.add(transaction.toDomain());

      }
    }

    return Result.success(groupedTransactions);
  }

  @override
  Future<Result<Map<String, List<Transaction>>>> findIncomeByDateGroupedByCategory(int monthAsNumber, int year) async {
    final box = await Hive.openBox<TransactionHiveObject>(dbName);

    final Map<String, List<Transaction>> groupedTransactions = {};
    groupedTransactions[""] = [];

    for (final transaction in box.values.where((value) => ((value.transactionType == TransactionTypeHiveObject.Deposit) && (value.date.month == monthAsNumber) && (value.date.year == year)))) {
      if (transaction.categoryId == null) {
        groupedTransactions[""]!.add(transaction.toDomain());

        continue;
      }

      if (!groupedTransactions.containsKey(transaction.categoryId)) {
        groupedTransactions[transaction.categoryId!] = [transaction.toDomain()];

      } else {
        groupedTransactions[transaction.categoryId!]!.add(transaction.toDomain());

      }
    }

    return Result.success(groupedTransactions);
  }

  @override
  Future<Result<String>> save(Transaction transaction) async {
    final box = await Hive.openBox<TransactionHiveObject>(dbName);

    final List<BalanceHiveObject> hiveSubBalances = [];
    for (final subBalance in transaction.transactedAmount) {
      hiveSubBalances.add(
        BalanceHiveObject(
          amount: subBalance.amount, 
          exchangeRate: subBalance.exchangeRate
        )
      );
    }

    try {
      await box.put(
        transaction.id, 
        TransactionHiveObject(
          id: transaction.id, 
          transactionType: TransactionTypeHiveObject.values.firstWhere((type) => type.name == transaction.transactionType.name),
          categoryId: transaction.categoryId, 
          date: transaction.date, 
          currencyId: transaction.currencyId, 
          description: transaction.description, 
          transactedAmount: hiveSubBalances, 
          relatedAccountId: transaction.relatedAccountId
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(transaction.id);
  }

  @override
  Future<Result<List<Transaction>>> findCreditPayments(String creditTransactionId) async {
    final List<Transaction> transactions = [];
    
    final creditTabBox = await Hive.openBox<CreditPaymentTabHiveObject>(creditPaymentTabDbName);

    final creditPaymentTab = creditTabBox.get(creditTransactionId);

    if (creditPaymentTab == null) return Result.success(transactions);

    final transactionBox = await Hive.openBox<TransactionHiveObject>(dbName);

    for (final creditPayment in creditPaymentTab.creditPaymentTransactions) {
      final paymentTransaction = transactionBox.get(creditPayment);

      if (paymentTransaction != null) transactions.add(paymentTransaction.toDomain());
    }

    return Result.success(transactions);
  }

  @override
  Future<Result<String>> registerCreditPayment(String creditTransactionId, String creditPaymentId) async {
    final creditTabBox = await Hive.openBox<CreditPaymentTabHiveObject>(creditPaymentTabDbName);

    late final CreditPaymentTabHiveObject creditPaymentTab;
    if (creditTabBox.containsKey(creditTransactionId)) {
      creditPaymentTab = creditTabBox.get(creditTransactionId)!;

      creditPaymentTab.creditPaymentTransactions.add(creditPaymentId);

    } else {
      creditPaymentTab = CreditPaymentTabHiveObject(creditTransactionId: creditTransactionId, creditPaymentTransactions: [creditPaymentId]);
    }

    await creditTabBox.put(creditPaymentTab.creditTransactionId, creditPaymentTab);

    return Result.success(creditPaymentId);
  }
}