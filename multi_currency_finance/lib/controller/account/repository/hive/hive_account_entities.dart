import 'package:hive/hive.dart';
import 'package:multi_currency_finance/controller/common/repository/hive/hive_type_constants.dart';
import 'package:multi_currency_finance/model/account/account.dart';
import 'package:multi_currency_finance/model/account/entities/balance.dart';
import 'package:multi_currency_finance/model/account/entities/balance_amount.dart';
import 'package:multi_currency_finance/model/common/domain-convertible/domain_convertible.interface.dart';

part 'hive_account_entities.g.dart';

@HiveType(typeId: HiveConstants.AccountHiveId)
class AccountHiveObject extends HiveObject implements DomainConvertible<Account> {
  @HiveField(0)
  late final String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String? description;

  @HiveField(3)
  late final String currencyId;

  @HiveField(4)
  late final List<BalanceHiveObject> balance;

  AccountHiveObject({required this.id, required this.name, this.description, required this.currencyId, required this.balance});

  @override
  Account toDomain() {
    return Account(
      id: this.id,
      name: this.name,
      description: this.description,
      currencyId: this.currencyId,
      balance: Balance(balanceQueue: this.balance.map((subBalance) => subBalance.toDomain()).toList())
    );
  }
}

@HiveType(typeId: HiveConstants.BalanceHiveId)
class BalanceHiveObject {
  @HiveField(0)
  late double amount;

  @HiveField(1)
  late final double exchangeRate;

  BalanceHiveObject({required this.amount, required this.exchangeRate});

  BalanceAmount toDomain() {
    return BalanceAmount(
      amount: this.amount,
      exchangeRate: this.exchangeRate
    );
  }
}