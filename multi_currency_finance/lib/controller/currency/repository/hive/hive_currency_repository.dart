import 'dart:math';

import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/controller/currency/repository/hive/hive_currency_entities.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/currency/currency.dart';
import 'package:multi_currency_finance/controller/currency/repository/errors/currency_not_found_error.dart';
import 'package:multi_currency_finance/controller/currency/repository/errors/main_currency_not_found_error.dart';
import 'package:multi_currency_finance/model/currency/repository/currency_repository.interface.dart';

class HiveCurrencyRepository extends HiveRepository<Currency, CurrencyHiveObject> implements ICurrencyRepository {
  static final HiveCurrencyRepository instance = HiveCurrencyRepository._();

  HiveCurrencyRepository._() : super(dbName: 'currencies', notFoundErrorFactory: () => CurrencyNotFoundError());

  @override
  Future<Result<Currency>> findMainCurrency() async {
    final box = await Hive.openBox<CurrencyHiveObject>(dbName);
    try {
      final mainCurrency = box.values.firstWhere((hiveCurrency) => hiveCurrency.isMain);

      return Result.success(mainCurrency.toDomain());
    } catch (e) {
      return Result.failure(MainCurrencyNotFoundError());
    }
  }

  @override
  Future<Result<String>> save(Currency currency) async {
    final box = await Hive.openBox<CurrencyHiveObject>(dbName);

    try {
      await box.put(
        currency.id, 
        CurrencyHiveObject(
          id: currency.id, 
          name: currency.name, 
          abbreviation: currency.abbreviation, 
          symbol: currency.symbol, 
          isMain: currency.isMain
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(currency.id);
  }
}