import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';

class AddInterestService implements IService<AddInterestRequest, AddInterestResponse> {
  final ICreditLineRepository _creditLineRepository;

  AddInterestService({
    required ICreditLineRepository creditLineRepository
  }) :
    _creditLineRepository = creditLineRepository;

  @override
  Future<Result<AddInterestResponse>> execute(AddInterestRequest params) async {
    final creditLineResult = await _creditLineRepository.findById(params.creditLineId);

    if (creditLineResult.isError) return Result.failure(creditLineResult.error);

    return Result.success(
      AddInterestResponse(balance: creditLineResult.value.addInterest(params.amount))
    );
  }

}

class AddInterestRequest {
  final String creditLineId;
  final double amount;

  AddInterestRequest({
    required this.creditLineId,
    required this.amount
  });
}

class AddInterestResponse {
  final double balance;

  AddInterestResponse({
    required this.balance
  });
}