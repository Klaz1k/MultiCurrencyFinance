import 'package:flutter/material.dart';
import 'package:multi_currency_finance/controller/account/entities/account_data.dart';
import 'package:multi_currency_finance/controller/account/repository/hive/hive_account_repository.dart';
import 'package:multi_currency_finance/controller/account/services/get_all_accounts_service.dart';
import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/credit/entities/credit_line_data.dart';
import 'package:multi_currency_finance/controller/credit/repository/hive/hive_credit_line_repository.dart';
import 'package:multi_currency_finance/controller/credit/services/get_all_credit_lines_service.dart';
import 'package:multi_currency_finance/controller/currency/repository/hive/hive_currency_repository.dart';
import 'package:multi_currency_finance/controller/transaction/repository/hive/hive_transaction_repository.dart';
import 'package:multi_currency_finance/controller/transaction/services/pay_credit_service.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';

class PayCreditScreen extends StatefulWidget {
  final IService<GetAllAccountsRequest, GetAllAccountsResponse>?
      getAllAccountsService;
  final IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse>?
      getAllCreditLinesService;
  final IService<PayCreditRequest, PayCreditResponse>? payCreditService;

  const PayCreditScreen({
    super.key,
    this.getAllAccountsService,
    this.getAllCreditLinesService,
    this.payCreditService,
  });

  @override
  State<PayCreditScreen> createState() => _PayCreditScreenState();
}

class _PayCreditScreenState extends State<PayCreditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  late final IService<GetAllAccountsRequest, GetAllAccountsResponse>
      _getAllAccountsService;
  late final IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse>
      _getAllCreditLinesService;
  late final IService<PayCreditRequest, PayCreditResponse> _payCreditService;

  late Future<Result<GetAllAccountsResponse>> _accountsFuture;
  late Future<Result<GetAllCreditLinesResponse>> _creditLinesFuture;

  String? _selectedAccountId;
  AccountData? _selectedAccount;
  String? _selectedCreditLineId;
  CreditLineData? _selectedCreditLine;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _getAllAccountsService = widget.getAllAccountsService ??
        GetAllAccountsService(
          accountRepository: HiveAccountRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );
    _getAllCreditLinesService = widget.getAllCreditLinesService ??
        GetAllCreditLinesService(
          creditLineRepository: HiveCreditLineRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );
    _payCreditService = widget.payCreditService ??
        PayCreditService(
          creditLineRepository: HiveCreditLineRepository.instance,
          transactionRepository: HiveTransactionRepository.instance,
          accountRepository: HiveAccountRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );

    _accountsFuture = _getAllAccountsService.execute(GetAllAccountsRequest());
    _creditLinesFuture =
        _getAllCreditLinesService.execute(GetAllCreditLinesRequest());
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double _creditLineTotalBalance(CreditLineData creditLine) {
    return creditLine.creditLedger.getCurrentBalance() +
        creditLine.interestLedger.getCurrentBalance();
  }

  Future<void> _submitForm() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final result = await _payCreditService.execute(
      PayCreditRequest(
        payingAccount: _selectedAccountId!,
        payedCreditLineId: _selectedCreditLineId!,
        amountPayedOff: double.parse(_amountController.text),
      ),
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (result.isError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not pay credit line.')),
      );
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pay Credit')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _buildAccountDropdown(),
                const SizedBox(height: 16),
                if (_selectedAccount != null) ...[
                  Text(
                    'Account Balance: ${_selectedAccount!.currencySymbol}${_selectedAccount!.balance.getCurrentBalance().toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                ],
                _buildCreditLineDropdown(),
                const SizedBox(height: 16),
                if (_selectedCreditLine != null) ...[
                  Text(
                    'Credit Line Balance: ${_selectedCreditLine!.currencySymbol}${_creditLineTotalBalance(_selectedCreditLine!).toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount to Pay',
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
                    if (_selectedAccount != null &&
                        number >
                            _selectedAccount!.balance.getCurrentBalance()) {
                      return 'Amount exceeds account balance';
                    }
                    if (_selectedCreditLine != null &&
                        number >
                            _creditLineTotalBalance(_selectedCreditLine!)) {
                      return 'Amount exceeds credit line balance';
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
                      : const Text('Pay Credit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountDropdown() {
    return FutureBuilder<Result<GetAllAccountsResponse>>(
      future: _accountsFuture,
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

        final accounts = snapshot.data!.value.accounts;
        return DropdownButtonFormField<String>(
          initialValue: _selectedAccountId,
          decoration: const InputDecoration(
            labelText: 'Paying Account',
            border: OutlineInputBorder(),
          ),
          hint: const Text('Select an account'),
          items: accounts.map((account) {
            return DropdownMenuItem<String>(
              value: account.id,
              child: Text(account.name),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedAccountId = value;
              _selectedAccount = accounts.firstWhere(
                (account) => account.id == value,
              );
            });
          },
          validator: (value) =>
              value == null ? 'Please select an account' : null,
        );
      },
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
}
