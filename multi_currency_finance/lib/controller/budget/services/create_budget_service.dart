import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/common/uuid/uuid_generator.dart';
import 'package:multi_currency_finance/model/budget/budget.dart';
import 'package:multi_currency_finance/model/budget/repository/budget_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class CreateBudgetService implements IService<CreateBudgetRequest, CreateBudgetResponse> {
  final IBudgetRepository _budgetRepository;

  CreateBudgetService({
    required IBudgetRepository budgetRepository
  }) : 
    _budgetRepository = budgetRepository;

  @override
  Future<Result<CreateBudgetResponse>> execute(CreateBudgetRequest params) async {
    final saveResult = await _budgetRepository.save(
      Budget(
        id: UuidGenerator.instance.v4(), 
        expenseCategoryId: params.expenseCategoryId, 
        amount: params.amount,
        usage: params.usage,
        currentMonth: params.currentMonth
      )
    );

    if (saveResult.isError) return Result.failure(saveResult.error);

    return Result.success(
      CreateBudgetResponse(budgetId: saveResult.value)
    );
  }

}

class CreateBudgetRequest {
  final String expenseCategoryId;
  final double amount;
  final double usage;
  final DateTime currentMonth;

  CreateBudgetRequest({
    required this.expenseCategoryId,
    required this.amount,
    required this.usage,
    required this.currentMonth
  });
}

class CreateBudgetResponse {
  final String budgetId;

  CreateBudgetResponse({
    required this.budgetId
  });
}