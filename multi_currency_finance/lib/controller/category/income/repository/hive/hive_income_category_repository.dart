import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/category/income/repository/hive/hive_income_category_entities.dart' show IncomeCategoryHiveObject;
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/controller/category/income/repository/errors/income_category_not_found_error.dart';
import 'package:multi_currency_finance/model/category/income/income_category.dart';
import 'package:multi_currency_finance/model/category/income/repository/income_category_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class HiveIncomeCategoryRepository extends HiveRepository<IncomeCategory, IncomeCategoryHiveObject>  implements IIncomeCategoryRepository {
  static final HiveIncomeCategoryRepository instance = HiveIncomeCategoryRepository._();

  HiveIncomeCategoryRepository._() : super(dbName: 'incomeCategories', notFoundErrorFactory: () => IncomeCategoryNotFoundError());

  @override
  Future<Result<String>> save(IncomeCategory entity) async {
    final box = await Hive.openBox<IncomeCategoryHiveObject>(dbName);

    await box.put(
      entity.id,
      IncomeCategoryHiveObject(
        id: entity.id, 
        name: entity.name
      )
    );

    return Result.success(entity.id);
  }

}