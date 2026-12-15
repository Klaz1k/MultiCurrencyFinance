import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/common/uuid/uuid_generator.dart';
import 'package:multi_currency_finance/model/account/entities/balance_amount.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';
import 'package:multi_currency_finance/model/transaction/repository/transaction_repository.interface.dart';
import 'package:multi_currency_finance/model/transaction/structures/transaction_type.dart';
import 'package:multi_currency_finance/model/transaction/transaction.dart';

class UseCreditService implements IService<UseCreditRequest, UseCreditResponse> {
  final ICreditLineRepository _creditLineRepository;
  final ITransactionRepository _transactionRepository;

  UseCreditService({
    required ICreditLineRepository creditLineRepository,
    required ITransactionRepository transactionRepository
  }) :
    _creditLineRepository = creditLineRepository,
    _transactionRepository = transactionRepository;

  @override
  Future<Result<UseCreditResponse>> execute(UseCreditRequest params) async {
    final creditLineResult = await _creditLineRepository.findById(params.creditLineId);

    if (creditLineResult.isError) return Result.failure(creditLineResult.error);
    final rollbackCreditLine = creditLineResult.value.clone();

    final transactionId = UuidGenerator.instance.v4();

    final usedCredit = creditLineResult.value.takeCredit(params.concept, transactionId, params.amount);

    final creditLineSaveResult = await _creditLineRepository.save(creditLineResult.value);

    if (creditLineSaveResult.isError) return Result.failure(creditLineSaveResult.error);

    final transactionSaveResult = await _transactionRepository.save(
      Transaction(
        id: transactionId, 
        transactionType: TransactionType.Credit, 
        date: DateTime.now(), 
        currencyId: creditLineResult.value.currencyId, 
        transactedAmount: [BalanceAmount(amount: usedCredit, exchangeRate: 1.0)],
        relatedAccountId: creditLineResult.value.id
      )
    );

    if (transactionSaveResult.isError) {
      await _creditLineRepository.save(rollbackCreditLine);
      return Result.failure(transactionSaveResult.error);
    }

    return Result.success(
      UseCreditResponse(
        transactionId: transactionSaveResult.value
      )
    );
  }
}

class UseCreditRequest {
  final String creditLineId;
  final String? categoryId;
  final String concept;
  final double amount;

  UseCreditRequest({
    required this.creditLineId,
    this.categoryId,
    required this.concept,
    required this.amount
  });
}

class UseCreditResponse {
  final String transactionId;

  UseCreditResponse({
    required this.transactionId
  });
}

