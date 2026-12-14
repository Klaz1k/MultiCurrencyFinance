import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';

class EditCreditLineService implements IService<EditCreditLineRequest, EditCreditLineResponse> {
  final ICreditLineRepository _creditLineRepository;

  EditCreditLineService({
    required ICreditLineRepository creditLineRepository
  }) :
    this._creditLineRepository = creditLineRepository;

  @override
  Future<Result<EditCreditLineResponse>> execute(EditCreditLineRequest params) async {
    var creditLineResult = await _creditLineRepository.findById(params.creditLineId);

    if (creditLineResult.isError) return Result.failure(creditLineResult.error);

    creditLineResult.value.name = params.name;
    creditLineResult.value.paymentDate = params.paymentDate;
    creditLineResult.value.cutoffDate = params.cutoffDate;

    var saveResult = await _creditLineRepository.save(creditLineResult.value);

    if (saveResult.isError) return Result.failure(saveResult.error);

    return Result.success(
      EditCreditLineResponse(creditLineId: saveResult.value)
    );
  }
}

class EditCreditLineRequest {
  final String creditLineId;
  final String name;
  final DateTime paymentDate;
  final DateTime cutoffDate;

  EditCreditLineRequest({
    required this.creditLineId,
    required this.name,
    required this.paymentDate,
    required this.cutoffDate
  });
}

class EditCreditLineResponse {
  final String creditLineId;

  EditCreditLineResponse({
    required this.creditLineId
  });
}