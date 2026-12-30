import 'package:multi_currency_finance/model/budget/entities/monthly_budget_usage_snapshot.dart';
import 'package:multi_currency_finance/model/common/repository/repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

abstract interface class IMonthlyBudgetSnapshotRepository implements IRepository<MonthlyBudgetUsageSnapshot> {
  Future<Result<List<MonthlyBudgetUsageSnapshot>>> findMonthlySnapshotsByCategory(String expenseCategoryId);
  Future<Result<List<MonthlyBudgetUsageSnapshot>>> findSnapshotsByMonth(DateTime month);
}