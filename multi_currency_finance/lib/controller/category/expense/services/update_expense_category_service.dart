import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/category/expense/expense_category.dart';
import 'package:multi_currency_finance/model/category/expense/repository/expense_category_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class UpdateExpenseCategoryService implements IService<UpdateExpenseCategoryRequest, UpdateExpenseCategoryResponse> {
  final IExpenseCategoryRepository _expenseCategoryRepository;
  
  UpdateExpenseCategoryService({required IExpenseCategoryRepository expenseCategoryRepository}) :
    _expenseCategoryRepository = expenseCategoryRepository;

  @override
  Future<Result<UpdateExpenseCategoryResponse>> execute(UpdateExpenseCategoryRequest params) async {
    final updatedCategory = ExpenseCategory(id: params.categoryId, name: params.categoryName);
    
    var saveResult = await _expenseCategoryRepository.save(
      updatedCategory
    );
    
    if (saveResult.isError) return Result.failure(saveResult.error);

    return Result.success(
      UpdateExpenseCategoryResponse(updatedCategory: updatedCategory)
    );
  }

}

class UpdateExpenseCategoryRequest {
  final String categoryId;
  final String categoryName;

  UpdateExpenseCategoryRequest({
    required this.categoryId,
    required this.categoryName
  });
}

class UpdateExpenseCategoryResponse {
  final ExpenseCategory updatedCategory;

  UpdateExpenseCategoryResponse({
    required this.updatedCategory
  });
}