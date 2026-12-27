import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/category/expense/repository/expense_category_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class DeleteExpenseCategoryService implements IService<DeleteExpenseCategoryRequest, DeleteExpenseCategoryResponse> {
  final IExpenseCategoryRepository _expenseCategoryRepository;

  DeleteExpenseCategoryService({required IExpenseCategoryRepository expenseCategoryRepository}) : 
    _expenseCategoryRepository = expenseCategoryRepository;

  @override
  Future<Result<DeleteExpenseCategoryResponse>> execute(DeleteExpenseCategoryRequest params) async {
    final deleteResult = await _expenseCategoryRepository.delete(params.categoryId);

    if (deleteResult.isError) return Result.failure(deleteResult.error);

    return Result.success(DeleteExpenseCategoryResponse(deletedCategoryId: deleteResult.value));
  }
}

class DeleteExpenseCategoryRequest {
  final String categoryId;

  DeleteExpenseCategoryRequest({
    required this.categoryId
  });
}

class DeleteExpenseCategoryResponse {
  final String deletedCategoryId;

  DeleteExpenseCategoryResponse({
    required this.deletedCategoryId
  });
}