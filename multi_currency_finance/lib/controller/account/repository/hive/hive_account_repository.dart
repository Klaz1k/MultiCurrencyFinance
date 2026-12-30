import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/account/repository/hive/hive_account_entities.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_repository.dart';
import 'package:multi_currency_finance/model/account/account.dart';
import 'package:multi_currency_finance/controller/account/repository/errors/account_not_found_error.dart';
import 'package:multi_currency_finance/model/account/repository/account_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class HiveAccountRepository extends HiveRepository<Account, AccountHiveObject> implements IAccountRepository {

  static final HiveAccountRepository instance = HiveAccountRepository._();

  HiveAccountRepository._() : super(dbName: 'accounts', notFoundErrorFactory: () => AccountNotFoundError());

  @override
  Future<Result<String>> save(Account account) async {
    final box = await Hive.openBox<AccountHiveObject>(dbName);

    final List<BalanceHiveObject> hiveSubBalances = [];
    for (final subBalance in account.balance.balanceQueue) {
      hiveSubBalances.add(
        BalanceHiveObject(
          amount: subBalance.amount, 
          exchangeRate: subBalance.exchangeRate
        )
      );
    }

    try {
      await box.put(
        account.id,
        AccountHiveObject(
          id: account.id, 
          name: account.name,
          description: account.description, 
          currencyId: account.currencyId, 
          balance: hiveSubBalances
        )
      );
    } on Error catch (error) {
      return Result.failure(error);
    }

    return Result.success(account.id);
  }
}