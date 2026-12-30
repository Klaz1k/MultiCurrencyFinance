import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/category/expense/repository/hive/hive_expense_category_entities.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/controller/category/expense/repository/errors/expense_category_not_found_error.dart';
import 'package:multi_currency_finance/model/category/expense/expense_category.dart';
import 'package:multi_currency_finance/model/category/expense/repository/expense_category_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class HiveExpenseCategoryRepository extends HiveRepository<ExpenseCategory, ExpenseCategoryHiveObject> implements IExpenseCategoryRepository {
  static final HiveExpenseCategoryRepository instance = HiveExpenseCategoryRepository._();

  HiveExpenseCategoryRepository._() : super(dbName: 'expenseCategories', notFoundErrorFactory: () => ExpenseCategoryNotFoundError());

  @override
  Future<Result<String>> save(ExpenseCategory entity) async {
    final box = await Hive.openBox<ExpenseCategoryHiveObject>(dbName);

    try {
      await box.put(
        entity.id,
        ExpenseCategoryHiveObject(
          id: entity.id, 
          name: entity.name
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(entity.id);
  }
}