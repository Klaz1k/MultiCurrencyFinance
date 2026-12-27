import 'package:flutter/material.dart';
import 'package:multi_currency_finance/controller/category/expense/repository/hive/hive_expense_category_repository.dart';
import 'package:multi_currency_finance/controller/category/expense/services/get_all_expense_categories_service.dart';
import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/credit/entities/credit_line_data.dart';
import 'package:multi_currency_finance/controller/credit/repository/hive/hive_credit_line_repository.dart';
import 'package:multi_currency_finance/controller/credit/services/get_all_credit_lines_service.dart';
import 'package:multi_currency_finance/controller/currency/repository/hive/hive_currency_repository.dart';
import 'package:multi_currency_finance/controller/transaction/repository/hive/hive_transaction_repository.dart';
import 'package:multi_currency_finance/controller/transaction/services/use_credit_service.dart';
import 'package:multi_currency_finance/model/category/expense/expense_category.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/view/category/create_expense_category_screen.dart';

class UseCreditScreen extends StatefulWidget {
  final IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse>?
      getAllCreditLinesService;
  final IService<GetAllExpenseCategoriesRequest,
          GetAllExpenseCategoriesResponse>?
      getAllExpenseCategoriesService;
  final IService<UseCreditRequest, UseCreditResponse>? useCreditService;

  const UseCreditScreen({
    super.key,
    this.getAllCreditLinesService,
    this.getAllExpenseCategoriesService,
    this.useCreditService,
  });

  @override
  State<UseCreditScreen> createState() => _UseCreditScreenState();
}

class _UseCreditScreenState extends State<UseCreditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _conceptController = TextEditingController();
  final _amountController = TextEditingController();

  late final IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse>
      _getAllCreditLinesService;
  late final IService<GetAllExpenseCategoriesRequest,
      GetAllExpenseCategoriesResponse> _getAllExpenseCategoriesService;
  late final IService<UseCreditRequest, UseCreditResponse> _useCreditService;

  late Future<Result<GetAllCreditLinesResponse>> _creditLinesFuture;
  List<ExpenseCategory> _categories = [];
  bool _isLoadingCategories = true;
  bool _isSubmitting = false;

  String? _selectedCreditLineId;
  CreditLineData? _selectedCreditLine;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _getAllCreditLinesService = widget.getAllCreditLinesService ??
        GetAllCreditLinesService(
          creditLineRepository: HiveCreditLineRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );
    _getAllExpenseCategoriesService = widget.getAllExpenseCategoriesService ??
        GetAllExpenseCategoriesService(
          expenseCategoryRepository: HiveExpenseCategoryRepository.instance,
        );
    _useCreditService = widget.useCreditService ??
        UseCreditService(
          creditLineRepository: HiveCreditLineRepository.instance,
          transactionRepository: HiveTransactionRepository.instance,
        );

    _creditLinesFuture =
        _getAllCreditLinesService.execute(GetAllCreditLinesRequest());
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoadingCategories = true);
    final result = await _getAllExpenseCategoriesService
        .execute(GetAllExpenseCategoriesRequest());
    if (!mounted) return;
    if (result.isError) {
      setState(() => _isLoadingCategories = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load expense categories.')),
      );
      return;
    }
    setState(() {
      _categories = result.value.categories;
      _isLoadingCategories = false;
    });
  }

  @override
  void dispose() {
    _conceptController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final result = await _useCreditService.execute(
      UseCreditRequest(
        creditLineId: _selectedCreditLineId!,
        categoryId: _selectedCategoryId,
        concept: _conceptController.text.trim(),
        amount: double.parse(_amountController.text),
      ),
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (result.isError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not record credit transaction.')),
      );
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Use Credit')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildCreditLineDropdown(),
                const SizedBox(height: 16),
                if (_selectedCreditLine != null) ...[
                  Text(
                    'Current Outstanding Balance: ${_selectedCreditLine!.currencySymbol}${(_selectedCreditLine!.creditLedger.getCurrentBalance() + _selectedCreditLine!.interestLedger.getCurrentBalance()).toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                ],
                _buildCategoryDropdown(),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _conceptController,
                  decoration: const InputDecoration(
                    labelText: 'Concept',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a concept';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an amount';
                    }
                    final number = double.tryParse(value);
                    if (number == null) {
                      return 'Please enter a valid number';
                    }
                    if (number <= 0) {
                      return 'Amount must be greater than zero';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Use Credit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreditLineDropdown() {
    return FutureBuilder<Result<GetAllCreditLinesResponse>>(
      future: _creditLinesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: Text('Unexpected Error'));
        }
        if (snapshot.data!.isError) {
          return Center(child: Text('Error: ${snapshot.data!.error}'));
        }

        final creditLines = snapshot.data!.value.creditLines;
        return DropdownButtonFormField<String>(
          initialValue: _selectedCreditLineId,
          decoration: const InputDecoration(
            labelText: 'Credit Line',
            border: OutlineInputBorder(),
          ),
          hint: const Text('Select a credit line'),
          items: creditLines.map((creditLine) {
            return DropdownMenuItem<String>(
              value: creditLine.id,
              child: Text(creditLine.name),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCreditLineId = value;
              _selectedCreditLine = creditLines.firstWhere(
                (creditLine) => creditLine.id == value,
              );
            });
          },
          validator: (value) =>
              value == null ? 'Please select a credit line' : null,
        );
      },
    );
  }

  Widget _buildCategoryDropdown() {
    if (_isLoadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    final items = [
      const DropdownMenuItem<String>(value: null, child: Text('No Category')),
      ..._categories.map((category) {
        return DropdownMenuItem<String>(
          value: category.id,
          child: Text(category.name),
        );
      }),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: _selectedCategoryId,
            decoration: const InputDecoration(
              labelText: 'Category (Optional)',
              border: OutlineInputBorder(),
            ),
            hint: const Text('Select a category'),
            items: items,
            onChanged: (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: 'Create new expense category',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CreateExpenseCategoryScreen(),
              ),
            ).then((result) {
              if (result == true) {
                _fetchCategories();
              }
            });
          },
        ),
      ],
    );
  }
}
