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
    creditLineResult.value.dueDay = params.dueDay;
    creditLineResult.value.closingDay = params.closingDay;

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
  final int dueDay;
  final int closingDay;

  EditCreditLineRequest({
    required this.creditLineId,
    required this.name,
    required this.dueDay,
    required this.closingDay
  });
}

class EditCreditLineResponse {
  final String creditLineId;

  EditCreditLineResponse({
    required this.creditLineId
  });
}