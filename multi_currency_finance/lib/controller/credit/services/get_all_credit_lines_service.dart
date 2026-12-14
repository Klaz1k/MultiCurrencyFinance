import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/credit/entities/credit_line_data.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';
import 'package:multi_currency_finance/model/currency/repository/currency_repository.interface.dart';

class GetAllCreditLinesService implements IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse> {
  final ICreditLineRepository _creditLineRepository;
  final ICurrencyRepository _currencyRepository;

  GetAllCreditLinesService({
    required ICreditLineRepository creditLineRepository,
    required ICurrencyRepository currencyRepository
  }) :
    _creditLineRepository = creditLineRepository,
    _currencyRepository = currencyRepository;

  @override
  Future<Result<GetAllCreditLinesResponse>> execute(GetAllCreditLinesRequest params) async {
    final creditLinesResult = await _creditLineRepository.findAll(params.page, params.perPage);

    if (creditLinesResult.isError) return Result.failure(creditLinesResult.error);

    List<CreditLineData> creditLineDataList = [];
    for (final creditLine in creditLinesResult.value) {
      final currencyResult = await _currencyRepository.findById(creditLine.currencyId);

      var currencySymbol = '';
      if (!currencyResult.isError) currencySymbol = currencyResult.value.symbol;

      creditLineDataList.add(
        CreditLineData(
          id: creditLine.id, 
          name: creditLine.name, 
          currencySymbol: currencySymbol, 
          cutoffDate: creditLine.cutoffDate, 
          paymentDate: creditLine.paymentDate, 
          creditLedger: creditLine.creditLedger, 
          interestLedger: creditLine.interestLedger
        )
      );
    }


    return Result.success(GetAllCreditLinesResponse(creditLines: creditLineDataList));
  }

}

class GetAllCreditLinesRequest {
  final int? page;
  final int? perPage;

  GetAllCreditLinesRequest({
    this.page,
    this.perPage
  });
}

class GetAllCreditLinesResponse {
  final List<CreditLineData> creditLines;

  GetAllCreditLinesResponse({
    required this.creditLines
  });
}