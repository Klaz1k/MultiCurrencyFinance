import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_type_constants.dart';
import 'package:multi_currency_finance/model/category/income/income_category.dart';
import 'package:multi_currency_finance/model/common/domain-convertible/domain_convertible.interface.dart';

part 'hive_income_category_entities.g.dart';

@HiveType(typeId: HiveConstants.IncomeCategoryHiveId)
class IncomeCategoryHiveObject extends HiveObject implements DomainConvertible<IncomeCategory> {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  IncomeCategoryHiveObject({
    required this.id,
    required this.name
  });

  @override
  IncomeCategory toDomain() {
    return IncomeCategory(
      id: this.id,
      name: this.name
    );
  }
}