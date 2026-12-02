import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/category/income/income_category.dart';
import 'package:multi_currency_finance/model/category/income/repository/income_category_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class UpdateIncomeCategoryService implements IService<UpdateIncomeCategoryRequest, UpdateIncomeCategoryResponse> {
  final IIncomeCategoryRepository _incomeCategoryRepository;
  
  UpdateIncomeCategoryService({required IIncomeCategoryRepository incomeCategoryRepository}) :
    _incomeCategoryRepository = incomeCategoryRepository;

  @override
  Future<Result<UpdateIncomeCategoryResponse>> execute(UpdateIncomeCategoryRequest params) async {
    final updatedCategory = IncomeCategory(id: params.categoryId, name: params.categoryName);
    
    var saveResult = await _incomeCategoryRepository.save(
      updatedCategory
    );
    
    if (saveResult.isError) return Result.failure(saveResult.error);

    return Result.success(
      UpdateIncomeCategoryResponse(updatedCategory: updatedCategory)
    );
  }

}

class UpdateIncomeCategoryRequest {
  final String categoryId;
  final String categoryName;

  UpdateIncomeCategoryRequest({
    required this.categoryId,
    required this.categoryName
  });
}

class UpdateIncomeCategoryResponse {
  final IncomeCategory updatedCategory;

  UpdateIncomeCategoryResponse({
    required this.updatedCategory
  });
}