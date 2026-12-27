import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';

class DeleteCreditLineService implements IService<DeleteCreditLineRequest, DeleteCreditLineResponse> {
  final ICreditLineRepository _creditLineRepository;

  DeleteCreditLineService({
    required ICreditLineRepository creditLineRepository
  }) :
    this._creditLineRepository = creditLineRepository;

  @override
  Future<Result<DeleteCreditLineResponse>> execute(DeleteCreditLineRequest params) async {
    final deleteResult = await _creditLineRepository.delete(params.creditLineId);

    if (deleteResult.isError) return Result.failure(deleteResult.error);

    return Result.success(
      DeleteCreditLineResponse(deletedCreditLineId: deleteResult.value)
    );
  }
}

class DeleteCreditLineRequest {
  final String creditLineId;

  DeleteCreditLineRequest({
    required this.creditLineId
  });
}

class DeleteCreditLineResponse {
  final String deletedCreditLineId;

  DeleteCreditLineResponse({
    required this.deletedCreditLineId
  });
}