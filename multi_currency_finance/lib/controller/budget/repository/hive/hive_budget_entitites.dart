import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_type_constants.dart';
import 'package:multi_currency_finance/model/budget/budget.dart';
import 'package:multi_currency_finance/model/budget/entities/monthly_budget_usage_snapshot.dart';
import 'package:multi_currency_finance/model/common/domain-convertible/domain_convertible.interface.dart';

part 'hive_budget_entities.g.dart';

@HiveType(typeId: HiveId.Budget)
class BudgetHiveObject extends HiveObject implements DomainConvertible<Budget> {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String expenseCategoryId;

  @HiveField(2)
  final DateTime currentMonth;

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final double usage;

  BudgetHiveObject({required this.id, required this.expenseCategoryId, required this.amount, required this.usage, required this.currentMonth});

  @override
  Budget toDomain() {
    return Budget(
      id: this.id, 
      expenseCategoryId: this.expenseCategoryId, 
      amount: this.amount, 
      usage: this.usage, 
      currentMonth: this.currentMonth
    );
  }
}

@HiveType(typeId: HiveId.MonthlyBudgetSnapshot)
class MonthlyBudgetUsageSnapshotHiveObject extends HiveObject implements DomainConvertible<MonthlyBudgetUsageSnapshot> {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String expenseCategoryId;

  @HiveField(2)
  final DateTime month;

  @HiveField(3)
  final double amountAlloted;

  @HiveField(4)
  final double usage;
  
  MonthlyBudgetUsageSnapshotHiveObject({required this.id, required this.expenseCategoryId, required this.month, required this.amountAlloted, required this.usage});
  
  @override
  MonthlyBudgetUsageSnapshot toDomain() {
    return MonthlyBudgetUsageSnapshot(
      id: this.id, 
      expenseCategoryId: this.expenseCategoryId, 
      month: this.month, 
      amountAlloted: this.amountAlloted, 
      usage: this.usage
    );
  }
  
}