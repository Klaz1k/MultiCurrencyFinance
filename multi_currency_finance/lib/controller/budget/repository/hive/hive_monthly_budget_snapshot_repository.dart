import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/budget/repository/errors/budget_snapshot_not_found_error.dart';
import 'package:multi_currency_finance/controller/budget/repository/hive/hive_budget_entitites.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/model/budget/entities/monthly_budget_usage_snapshot.dart';
import 'package:multi_currency_finance/model/budget/repository/monthly_budget_snapshot_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class HiveMonthlyBudgetSnapshotRepository extends HiveRepository<MonthlyBudgetUsageSnapshot, MonthlyBudgetUsageSnapshotHiveObject> implements IMonthlyBudgetSnapshotRepository {
  
  static final HiveMonthlyBudgetSnapshotRepository instance = HiveMonthlyBudgetSnapshotRepository._();

  HiveMonthlyBudgetSnapshotRepository._() : super(dbName: 'budgetSnapshots', notFoundErrorFactory: () => BudgetSnapshotNotFoundError());

  @override
  Future<Result<String>> save(MonthlyBudgetUsageSnapshot budgetSnapshot) async {
    final box = await Hive.openBox<MonthlyBudgetUsageSnapshotHiveObject>(dbName);

    try {
      await box.put(
        budgetSnapshot.id,
        MonthlyBudgetUsageSnapshotHiveObject(
          id: budgetSnapshot.id, 
          expenseCategoryId: budgetSnapshot.expenseCategoryId, 
          amountAlloted: budgetSnapshot.amountAlloted, 
          usage: budgetSnapshot.usage, 
          month: budgetSnapshot.month
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(budgetSnapshot.id);
  }

  @override
  Future<Result<List<MonthlyBudgetUsageSnapshot>>> findMonthlySnapshotsByCategory(String expenseCategoryId) async {
    final box = await Hive.openBox<MonthlyBudgetUsageSnapshot>(dbName);

    
  }

  @override
  Future<Result<List<MonthlyBudgetUsageSnapshot>>> findSnapshotsByMonth(DateTime month) {
    
  }
  
  

}