import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/errors/entity_not_found_error.dart';
import 'package:multi_currency_finance/model/common/domain-convertible/domain_convertible.interface.dart';
import 'package:multi_currency_finance/model/common/repository/repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

abstract class HiveRepository<T, HiveT extends DomainConvertible<T>> implements IRepository<T> {
  final String dbName;
  final EntityNotFoundError Function() _notFoundErrorFactory;

  HiveRepository({
    required this.dbName,
    required EntityNotFoundError Function() notFoundErrorFactory
  }) : 
    _notFoundErrorFactory = notFoundErrorFactory;

  @override
  Future<Result<int>> clear() async {
    final box = await Hive.openBox<HiveT>(dbName);

    final int length = box.length;

    await box.clear();

    return Result.success(length);
  }

  @override
  Future<Result<String>> delete(String id) async {
    final box = await Hive.openBox<HiveT>(dbName);

    if (!box.containsKey(id)) return Result.failure(_notFoundErrorFactory());

    await box.delete(id);

    return Result.success(id);
  }

  @override
  Future<Result<List<T>>> findAll(int? page, int? perPage) async {
    final box = await Hive.openBox<HiveT>(dbName);
    final List<T> entities = [];

    if (page == null || perPage == null) {
      for (final hiveEntry in box.values) {
        entities.add(hiveEntry.toDomain());
      }
    } else {
      for (final hiveIncomeCategory in box.values.skip(page*perPage).take(perPage)) {
        entities.add(hiveIncomeCategory.toDomain());
      }
    }

    return Result.success(entities);
  }

  @override
  Future<Result<T>> findById(String id) async {
    final box = await Hive.openBox<HiveT>(dbName);

    final hiveObject = box.get(id);

    if (hiveObject == null) return Result.failure(_notFoundErrorFactory());

    return Result.success(hiveObject.toDomain());
  }

  @override
  Future<Result<String>> save(T entity);
}