import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/category/income/repository/income_category_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class DeleteIncomeCategoryService implements IService<DeleteIncomeCategoryRequest, DeleteIncomeCategoryResponse> {
  final IIncomeCategoryRepository _incomeCategoryRepository;

  DeleteIncomeCategoryService({required IIncomeCategoryRepository incomeCategoryRepository}) :
    _incomeCategoryRepository = incomeCategoryRepository;

  @override
  Future<Result<DeleteIncomeCategoryResponse>> execute(DeleteIncomeCategoryRequest params) async {
    final deleteResult = await _incomeCategoryRepository.delete(params.categoryId);

    if (deleteResult.isError) return Result.failure(deleteResult.error);

    return Result.success(DeleteIncomeCategoryResponse(deletedCategoryId: deleteResult.value));
  }
}

class DeleteIncomeCategoryRequest {
  final String categoryId;

  DeleteIncomeCategoryRequest({
    required this.categoryId
  });
}

class DeleteIncomeCategoryResponse {
  final String deletedCategoryId;

  DeleteIncomeCategoryResponse({
    required this.deletedCategoryId
  });
}