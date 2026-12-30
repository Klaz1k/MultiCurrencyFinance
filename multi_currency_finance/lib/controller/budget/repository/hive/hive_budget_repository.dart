import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/budget/repository/errors/budget_not_found_error.dart';
import 'package:multi_currency_finance/controller/budget/repository/hive/hive_budget_entitites.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/model/budget/budget.dart';
import 'package:multi_currency_finance/model/budget/repository/budget_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class HiveBudgetRepository extends HiveRepository<Budget, BudgetHiveObject> implements IBudgetRepository {

  static final HiveBudgetRepository instance = HiveBudgetRepository._();

  HiveBudgetRepository._() : super(dbName: 'budgets', notFoundErrorFactory: () => BudgetNotFoundError());

  @override
  Future<Result<String>> save(Budget budget) async {
    final box = await Hive.openBox<BudgetHiveObject>(dbName);

    try {
      await box.put(
      budget.id,
        BudgetHiveObject(
          id: budget.id, 
          expenseCategoryId: budget.expenseCategoryId, 
          amount: budget.amount, 
          usage: budget.usage, 
          currentMonth: budget.currentMonth
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(budget.id);
  }


}