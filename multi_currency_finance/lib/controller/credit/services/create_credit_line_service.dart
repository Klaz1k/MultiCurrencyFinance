import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/common/uuid/uuid_generator.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/credit_line.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';
import 'package:multi_currency_finance/model/currency/repository/currency_repository.interface.dart';

class CreateCreditLineService implements IService<CreateCreditLineRequest, CreateCreditLineResponse> {
  final ICreditLineRepository _creditLineRepository;
  final ICurrencyRepository _currencyRepository;

  CreateCreditLineService({
    required ICreditLineRepository creditLineRepository,
    required ICurrencyRepository currencyRepository
  }) :
    _creditLineRepository = creditLineRepository,
    _currencyRepository = currencyRepository;

  @override
  Future<Result<CreateCreditLineResponse>> execute(CreateCreditLineRequest params) async {
    final currencyResult = await this._currencyRepository.findById(params.currencyId);

    if (currencyResult.isError) return Result.failure(currencyResult.error);

    final saveResult = await _creditLineRepository.save(
      CreditLine(
        id: UuidGenerator.instance.v4(), 
        name: params.name, 
        currencyId: params.currencyId, 
        cutoffDate: params.cutoffDate, 
        paymentDate: params.paymentDate, 
        creditLedger: CreditLedger(ledgerEntries: []), 
        interestLedger: InterestLedger(ledgerEntries: [])
      )
    );

    if (saveResult.isError) return Result.failure(saveResult.error);

    return Result.success(
      CreateCreditLineResponse(
        creditLineId: saveResult.value
      )
    );
  }

}

class CreateCreditLineRequest {
  final String name;
  final String currencyId;
  final DateTime cutoffDate;
  final DateTime paymentDate;

  CreateCreditLineRequest({
    required this.name,
    required this.currencyId,
    required this.cutoffDate,
    required this.paymentDate
  });
}

class CreateCreditLineResponse {
  final String creditLineId;

  CreateCreditLineResponse({
    required this.creditLineId
  });
}