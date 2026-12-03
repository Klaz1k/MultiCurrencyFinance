import 'package:flutter/material.dart';
import 'package:multi_currency_finance/controller/category/expense/repository/hive/hive_expense_category_repository.dart';
import 'package:multi_currency_finance/controller/category/expense/services/delete_expense_category_service.dart';
import 'package:multi_currency_finance/controller/category/expense/services/get_all_expense_categories_service.dart';
import 'package:multi_currency_finance/controller/category/expense/services/update_expense_category_service.dart';
import 'package:multi_currency_finance/controller/category/income/repository/hive/hive_income_category_repository.dart';
import 'package:multi_currency_finance/controller/category/income/services/delete_income_category_service.dart';
import 'package:multi_currency_finance/controller/category/income/services/get_all_income_categories_service.dart';
import 'package:multi_currency_finance/controller/category/income/services/update_income_category_service.dart';
import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/model/category/expense/expense_category.dart';
import 'package:multi_currency_finance/model/category/income/income_category.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

enum _CategoryType { expense, income }

class _CategoryEntry {
  final String id;
  final String name;
  final _CategoryType type;

  const _CategoryEntry({
    required this.id,
    required this.name,
    required this.type,
  });

  String get typeLabel =>
      type == _CategoryType.expense ? 'Expense' : 'Income';

  factory _CategoryEntry.fromExpense(ExpenseCategory category) =>
      _CategoryEntry(
        id: category.id,
        name: category.name,
        type: _CategoryType.expense,
      );

  factory _CategoryEntry.fromIncome(IncomeCategory category) =>
      _CategoryEntry(
        id: category.id,
        name: category.name,
        type: _CategoryType.income,
      );
}

class CategoryManagementScreen extends StatefulWidget {
  final IService<GetAllExpenseCategoriesRequest,
      GetAllExpenseCategoriesResponse>? getAllExpenseCategoriesService;
  final IService<GetAllIncomeCategoriesRequest,
      GetAllIncomeCategoriesResponse>? getAllIncomeCategoriesService;
  final IService<UpdateExpenseCategoryRequest, UpdateExpenseCategoryResponse>?
      updateExpenseCategoryService;
  final IService<UpdateIncomeCategoryRequest, UpdateIncomeCategoryResponse>?
      updateIncomeCategoryService;
  final IService<DeleteExpenseCategoryRequest, DeleteExpenseCategoryResponse>?
      deleteExpenseCategoryService;
  final IService<DeleteIncomeCategoryRequest, DeleteIncomeCategoryResponse>?
      deleteIncomeCategoryService;

  const CategoryManagementScreen({
    super.key,
    this.getAllExpenseCategoriesService,
    this.getAllIncomeCategoriesService,
    this.updateExpenseCategoryService,
    this.updateIncomeCategoryService,
    this.deleteExpenseCategoryService,
    this.deleteIncomeCategoryService,
  });

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen>
    with SingleTickerProviderStateMixin {
  late final IService<GetAllExpenseCategoriesRequest,
      GetAllExpenseCategoriesResponse> _getAllExpenseCategoriesService;
  late final IService<GetAllIncomeCategoriesRequest,
      GetAllIncomeCategoriesResponse> _getAllIncomeCategoriesService;
  late final IService<UpdateExpenseCategoryRequest,
      UpdateExpenseCategoryResponse> _updateExpenseCategoryService;
  late final IService<UpdateIncomeCategoryRequest,
      UpdateIncomeCategoryResponse> _updateIncomeCategoryService;
  late final IService<DeleteExpenseCategoryRequest,
      DeleteExpenseCategoryResponse> _deleteExpenseCategoryService;
  late final IService<DeleteIncomeCategoryRequest,
      DeleteIncomeCategoryResponse> _deleteIncomeCategoryService;

  late final TabController _tabController;

  bool _isLoading = true;
  String? _busyCategoryId;

  List<ExpenseCategory> _expenseCategories = [];
  List<IncomeCategory> _incomeCategories = [];
  String? _expenseLoadError;
  String? _incomeLoadError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _getAllExpenseCategoriesService = widget.getAllExpenseCategoriesService ??
        GetAllExpenseCategoriesService(
          expenseCategoryRepository: HiveExpenseCategoryRepository.instance,
        );
    _getAllIncomeCategoriesService = widget.getAllIncomeCategoriesService ??
        GetAllIncomeCategoriesService(
          incomeCategoryRepository: HiveIncomeCategoryRepository.instance,
        );
    _updateExpenseCategoryService = widget.updateExpenseCategoryService ??
        UpdateExpenseCategoryService(
          expenseCategoryRepository: HiveExpenseCategoryRepository.instance,
        );
    _updateIncomeCategoryService = widget.updateIncomeCategoryService ??
        UpdateIncomeCategoryService(
          incomeCategoryRepository: HiveIncomeCategoryRepository.instance,
        );
    _deleteExpenseCategoryService = widget.deleteExpenseCategoryService ??
        DeleteExpenseCategoryService(
          expenseCategoryRepository: HiveExpenseCategoryRepository.instance,
        );
    _deleteIncomeCategoryService = widget.deleteIncomeCategoryService ??
        DeleteIncomeCategoryService(
          incomeCategoryRepository: HiveIncomeCategoryRepository.instance,
        );

    _loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _expenseLoadError = null;
      _incomeLoadError = null;
    });

    final results = await Future.wait([
      _getAllExpenseCategoriesService.execute(GetAllExpenseCategoriesRequest()),
      _getAllIncomeCategoriesService.execute(GetAllIncomeCategoriesRequest()),
    ]);

    if (!mounted) return;

    final expenseResult =
        results[0] as Result<GetAllExpenseCategoriesResponse>;
    final incomeResult =
        results[1] as Result<GetAllIncomeCategoriesResponse>;

    setState(() {
      if (expenseResult.isError) {
        _expenseLoadError = 'Failed to load expense categories.';
      } else {
        _expenseCategories = List.of(expenseResult.value.categories);
      }

      if (incomeResult.isError) {
        _incomeLoadError = 'Failed to load income categories.';
      } else {
        _incomeCategories = List.of(incomeResult.value.categories);
      }

      _isLoading = false;
    });
  }

  Future<void> _editCategory(_CategoryEntry entry) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => _EditCategoryDialog(
        initialName: entry.name,
        typeLabel: entry.typeLabel,
      ),
    );

    if (newName == null || !mounted) return;

    setState(() => _busyCategoryId = entry.id);

    bool isError;
    if (entry.type == _CategoryType.expense) {
      final result = await _updateExpenseCategoryService.execute(
        UpdateExpenseCategoryRequest(
          categoryId: entry.id,
          categoryName: newName,
        ),
      );
      isError = result.isError;
      if (!isError && mounted) {
        final updated = result.value.updatedCategory;
        setState(() {
          final index =
              _expenseCategories.indexWhere((c) => c.id == updated.id);
          if (index != -1) {
            _expenseCategories[index] = updated;
          }
        });
      }
    } else {
      final result = await _updateIncomeCategoryService.execute(
        UpdateIncomeCategoryRequest(
          categoryId: entry.id,
          categoryName: newName,
        ),
      );
      isError = result.isError;
      if (!isError && mounted) {
        final updated = result.value.updatedCategory;
        setState(() {
          final index =
              _incomeCategories.indexWhere((c) => c.id == updated.id);
          if (index != -1) {
            _incomeCategories[index] = updated;
          }
        });
      }
    }

    if (!mounted) return;

    setState(() => _busyCategoryId = null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isError
              ? 'Failed to update ${entry.typeLabel.toLowerCase()} category.'
              : '${entry.typeLabel} category updated to "$newName".',
        ),
      ),
    );
  }

  Future<void> _confirmAndDeleteCategory(_CategoryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _DeleteCategoryDialog(entry: entry),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busyCategoryId = entry.id);

    bool isError;
    if (entry.type == _CategoryType.expense) {
      final result = await _deleteExpenseCategoryService.execute(
        DeleteExpenseCategoryRequest(categoryId: entry.id),
      );
      isError = result.isError;
      if (!isError && mounted) {
        final deletedId = result.value.deletedCategoryId;
        setState(() {
          _expenseCategories.removeWhere((c) => c.id == deletedId);
        });
      }
    } else {
      final result = await _deleteIncomeCategoryService.execute(
        DeleteIncomeCategoryRequest(categoryId: entry.id),
      );
      isError = result.isError;
      if (!isError && mounted) {
        final deletedId = result.value.deletedCategoryId;
        setState(() {
          _incomeCategories.removeWhere((c) => c.id == deletedId);
        });
      }
    }

    if (!mounted) return;

    setState(() => _busyCategoryId = null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isError
              ? 'Failed to delete "${entry.name}".'
              : '${entry.typeLabel} category "${entry.name}" deleted.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadCategories,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colorScheme.primary,
          tabs: [
            Tab(
              icon: const Icon(Icons.trending_down),
              text: _isLoading
                  ? 'Expenses'
                  : 'Expenses (${_expenseCategories.length})',
            ),
            Tab(
              icon: const Icon(Icons.trending_up),
              text: _isLoading
                  ? 'Income'
                  : 'Income (${_incomeCategories.length})',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCategoryTab(_CategoryType.expense),
                _buildCategoryTab(_CategoryType.income),
              ],
            ),
    );
  }

  Widget _buildCategoryTab(_CategoryType type) {
    final isExpense = type == _CategoryType.expense;
    final error = isExpense ? _expenseLoadError : _incomeLoadError;
    final entries = isExpense
        ? _expenseCategories.map(_CategoryEntry.fromExpense).toList()
        : _incomeCategories.map(_CategoryEntry.fromIncome).toList();

    if (error != null && entries.isEmpty) {
      return _StatePlaceholder(
        icon: Icons.error_outline_rounded,
        message: error,
        actionLabel: 'Retry',
        onAction: _loadCategories,
      );
    }

    if (entries.isEmpty) {
      return _StatePlaceholder(
        icon: isExpense ? Icons.trending_down : Icons.trending_up,
        message: isExpense
            ? 'No expense categories stored yet.'
            : 'No income categories stored yet.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCategories,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return _CategoryCard(
            entry: entry,
            isBusy: _busyCategoryId == entry.id,
            onEdit: () => _editCategory(entry),
            onDelete: () => _confirmAndDeleteCategory(entry),
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final _CategoryEntry entry;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.entry,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isExpense = entry.type == _CategoryType.expense;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: isExpense
              ? colorScheme.errorContainer
              : colorScheme.primaryContainer,
          foregroundColor: isExpense
              ? colorScheme.onErrorContainer
              : colorScheme.onPrimaryContainer,
          child: Icon(
            isExpense ? Icons.trending_down : Icons.trending_up,
            size: 20,
          ),
        ),
        title: Text(
          entry.name,
          style: theme.textTheme.titleMedium,
        ),
        trailing: isBusy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit ${entry.typeLabel.toLowerCase()} category',
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colorScheme.error,
                    ),
                    tooltip: 'Delete ${entry.typeLabel.toLowerCase()} category',
                    onPressed: onDelete,
                  ),
                ],
              ),
      ),
    );
  }
}

class _EditCategoryDialog extends StatefulWidget {
  final String initialName;
  final String typeLabel;

  const _EditCategoryDialog({
    required this.initialName,
    required this.typeLabel,
  });

  @override
  State<_EditCategoryDialog> createState() => _EditCategoryDialogState();
}

class _EditCategoryDialogState extends State<_EditCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_nameController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.typeLabel} Category'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a category name';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _DeleteCategoryDialog extends StatelessWidget {
  final _CategoryEntry entry;

  const _DeleteCategoryDialog({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      icon: Icon(
        Icons.warning_amber_rounded,
        color: colorScheme.error,
        size: 40,
      ),
      title: Text('Delete ${entry.typeLabel} Category'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to delete "${entry.name}"?',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This action is permanent and cannot be undone. '
                    'Existing transactions linked to this category will no '
                    'longer appear under it in reports or transaction details.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

class _StatePlaceholder extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _StatePlaceholder({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
