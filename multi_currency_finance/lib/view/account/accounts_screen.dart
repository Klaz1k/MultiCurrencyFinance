import 'package:flutter/material.dart';
import 'package:multi_currency_finance/controller/account/entities/account_data.dart';
import 'package:multi_currency_finance/controller/account/repository/hive/hive_account_repository.dart';
import 'package:multi_currency_finance/controller/account/services/delete_account_service.dart';
import 'package:multi_currency_finance/controller/account/services/get_all_accounts_service.dart';
import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/credit/entities/credit_line_data.dart';
import 'package:multi_currency_finance/controller/credit/repository/hive/hive_credit_line_repository.dart';
import 'package:multi_currency_finance/controller/credit/services/create_credit_line_service.dart';
import 'package:multi_currency_finance/controller/credit/services/delete_credit_line_service.dart';
import 'package:multi_currency_finance/controller/credit/services/edit_credit_line_service.dart';
import 'package:multi_currency_finance/controller/credit/services/get_all_credit_lines_service.dart';
import 'package:multi_currency_finance/controller/currency/repository/hive/hive_currency_repository.dart';
import 'package:multi_currency_finance/controller/currency/services/get_all_currencies_service.dart';
import 'package:multi_currency_finance/view/account/create_account_screen.dart';
import 'package:multi_currency_finance/view/account/edit_account_screen.dart';
import 'package:multi_currency_finance/view/credit/create_credit_line_screen.dart';
import 'package:multi_currency_finance/view/credit/edit_credit_line_screen.dart';
import 'package:multi_currency_finance/view/credit/widgets/credit_line_day_field.dart';

class AccountsScreen extends StatefulWidget {
  final IService<GetAllAccountsRequest, GetAllAccountsResponse>?
      getAllAccountsService;
  final IService<DeleteAccountRequest, DeleteAccountResponse>?
      deleteAccountService;
  final IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse>?
      getAllCreditLinesService;
  final IService<DeleteCreditLineRequest, DeleteCreditLineResponse>?
      deleteCreditLineService;
  final IService<CreateCreditLineRequest, CreateCreditLineResponse>?
      createCreditLineService;
  final IService<EditCreditLineRequest, EditCreditLineResponse>?
      editCreditLineService;
  final IService<GetAllCurrenciesRequest, GetAllCurrenciesResponse>?
      getAllCurrenciesService;
  final DateTime? referenceDate;

  const AccountsScreen({
    super.key,
    this.getAllAccountsService,
    this.deleteAccountService,
    this.getAllCreditLinesService,
    this.deleteCreditLineService,
    this.createCreditLineService,
    this.editCreditLineService,
    this.getAllCurrenciesService,
    this.referenceDate,
  });

  @override
  AccountsScreenState createState() => AccountsScreenState();
}

class AccountsScreenState extends State<AccountsScreen> {
  final List<AccountData> _accounts = [];
  final List<CreditLineData> _creditLines = [];
  bool _isLoadingAccounts = false;
  bool _isLoadingCreditLines = false;
  bool _hasMoreAccounts = true;
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;
  final int _perPage = 10;

  late final IService<GetAllAccountsRequest, GetAllAccountsResponse>
      _getAllAccountsService;
  late final IService<DeleteAccountRequest, DeleteAccountResponse>
      _deleteAccountService;
  late final IService<GetAllCreditLinesRequest, GetAllCreditLinesResponse>
      _getAllCreditLinesService;
  late final IService<DeleteCreditLineRequest, DeleteCreditLineResponse>
      _deleteCreditLineService;

  @override
  void initState() {
    super.initState();
    _getAllAccountsService = widget.getAllAccountsService ??
        GetAllAccountsService(
          accountRepository: HiveAccountRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );
    _deleteAccountService = widget.deleteAccountService ??
        DeleteAccountService(
          accountRepository: HiveAccountRepository.instance,
        );
    _getAllCreditLinesService = widget.getAllCreditLinesService ??
        GetAllCreditLinesService(
          creditLineRepository: HiveCreditLineRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );
    _deleteCreditLineService = widget.deleteCreditLineService ??
        DeleteCreditLineService(
          creditLineRepository: HiveCreditLineRepository.instance,
        );

    _loadMoreAccounts();
    _loadCreditLines();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !_isLoadingAccounts &&
          _hasMoreAccounts) {
        _loadMoreAccounts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMoreAccounts() async {
    if (_isLoadingAccounts) return;

    setState(() {
      _isLoadingAccounts = true;
    });

    try {
      final newAccounts = await _getAllAccountsService.execute(
        GetAllAccountsRequest(page: _currentPage, perPage: _perPage),
      );

      if (!mounted) return;

      if (newAccounts.isError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newAccounts.error.runtimeType.toString()),
            duration: Durations.medium2,
          ),
        );
        return;
      }

      setState(() {
        _accounts.addAll(newAccounts.value.accounts);
        _hasMoreAccounts = newAccounts.value.accounts.length >= _perPage;
        _currentPage++;
      });
    } catch (e) {
      debugPrint('Error fetching accounts: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAccounts = false;
        });
      }
    }
  }

  Future<void> _loadCreditLines() async {
    if (_isLoadingCreditLines) return;

    setState(() {
      _isLoadingCreditLines = true;
    });

    try {
      final creditLinesResult =
          await _getAllCreditLinesService.execute(GetAllCreditLinesRequest());

      if (!mounted) return;

      if (creditLinesResult.isError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(creditLinesResult.error.runtimeType.toString()),
            duration: Durations.medium2,
          ),
        );
        return;
      }

      setState(() {
        _creditLines
          ..clear()
          ..addAll(creditLinesResult.value.creditLines);
      });
    } catch (e) {
      debugPrint('Error fetching credit lines: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCreditLines = false;
        });
      }
    }
  }

  void _refreshAccounts() {
    _accounts.clear();
    _currentPage = 0;
    _hasMoreAccounts = true;
    _loadMoreAccounts();
  }

  void _refreshCreditLines() {
    _loadCreditLines();
  }

  Future<void> _openCreateAccount() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const CreateAccountScreen()),
    );
    if (result == true) {
      _refreshAccounts();
    }
  }

  Future<void> _openCreateCreditLine() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateCreditLineScreen(
          getAllCurrenciesService: widget.getAllCurrenciesService,
          createCreditLineService: widget.createCreditLineService,
        ),
      ),
    );
    if (result == true) {
      _refreshCreditLines();
    }
  }

  void _showCreateOptionsSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: const Text('New Account'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openCreateAccount();
                },
              ),
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: const Text('New Credit Line'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _openCreateCreditLine();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _editAccount(AccountData account) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAccountScreen(account: account),
      ),
    ).then((result) {
      if (result == true) {
        _refreshAccounts();
      }
    });
  }

  void _deleteAccount(AccountData account) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: Text('Are you sure you want to delete ${account.name}?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                final deleteResult = await _deleteAccountService
                    .execute(DeleteAccountRequest(accountId: account.id));

                if (!mounted) return;

                if (deleteResult.isError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${account.name} could not be Deleted'),
                    ),
                  );
                } else {
                  setState(() {
                    _accounts
                        .removeWhere((a) => a.id == deleteResult.value.accountId);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${account.name} Succesfully Deleted'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _editCreditLine(CreditLineData creditLine) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCreditLineScreen(
          creditLine: creditLine,
          editCreditLineService: widget.editCreditLineService,
        ),
      ),
    ).then((result) {
      if (result == true) {
        _refreshCreditLines();
      }
    });
  }

  void _deleteCreditLine(CreditLineData creditLine) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Credit Line'),
          content: Text('Are you sure you want to delete ${creditLine.name}?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                final deleteResult = await _deleteCreditLineService.execute(
                  DeleteCreditLineRequest(creditLineId: creditLine.id),
                );

                if (!mounted) return;

                if (deleteResult.isError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${creditLine.name} could not be deleted'),
                    ),
                  );
                } else {
                  setState(() {
                    _creditLines.removeWhere(
                      (c) => c.id == deleteResult.value.deletedCreditLineId,
                    );
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${creditLine.name} successfully deleted'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onAdd,
    required String addTooltip,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: addTooltip,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          _buildSectionHeader(
            title: 'Accounts',
            onAdd: _openCreateAccount,
            addTooltip: 'Create account',
          ),
          if (_accounts.isEmpty && !_isLoadingAccounts)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('No accounts stored yet.'),
            ),
          ..._accounts.map(
            (account) => AccountCard(
              account: account,
              onEdit: () => _editAccount(account),
              onDelete: () => _deleteAccount(account),
            ),
          ),
          if (_isLoadingAccounts)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_hasMoreAccounts && _accounts.isNotEmpty)
            Center(
              child: TextButton(
                onPressed: _loadMoreAccounts,
                child: const Text('Load more accounts'),
              ),
            ),
          const Divider(height: 24),
          _buildSectionHeader(
            title: 'Credit Lines',
            onAdd: _openCreateCreditLine,
            addTooltip: 'Create credit line',
          ),
          if (_isLoadingCreditLines)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_creditLines.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('No credit lines stored yet.'),
            )
          else
            ..._creditLines.map(
              (creditLine) => CreditLineCard(
                creditLine: creditLine,
                referenceDate: widget.referenceDate,
                onEdit: () => _editCreditLine(creditLine),
                onDelete: () => _deleteCreditLine(creditLine),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateOptionsSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}

void _showEditDeleteMenu({
  required BuildContext context,
  required LongPressStartDetails details,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  final RenderBox overlay =
      Overlay.of(context).context.findRenderObject() as RenderBox;

  showMenu<String>(
    context: context,
    position: RelativeRect.fromLTRB(
      details.globalPosition.dx,
      details.globalPosition.dy,
      overlay.size.width - details.globalPosition.dx,
      overlay.size.height - details.globalPosition.dy,
    ),
    items: const <PopupMenuEntry<String>>[
      PopupMenuItem<String>(
        value: 'edit',
        child: Text('Edit'),
      ),
      PopupMenuItem<String>(
        value: 'delete',
        child: Text('Delete'),
      ),
    ],
  ).then((String? value) {
    if (value == 'edit') {
      onEdit();
    } else if (value == 'delete') {
      onDelete();
    }
  });
}

class AccountCard extends StatefulWidget {
  final AccountData account;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AccountCard({
    super.key,
    required this.account,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  AccountCardState createState() => AccountCardState();
}

class AccountCardState extends State<AccountCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (details) => _showEditDeleteMenu(
        context: context,
        details: details,
        onEdit: widget.onEdit,
        onDelete: widget.onDelete,
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Column(
            children: [
              ListTile(
                title: Text(widget.account.name),
                trailing: Text(
                  '${widget.account.currencySymbol}${widget.account.balance.getCurrentBalance().toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_isExpanded)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: widget.account.balance.balanceQueue
                        .map(
                          (balanceAmount) => Text(
                            'Amount: ${balanceAmount.amount.toStringAsFixed(2)} at ${balanceAmount.exchangeRate.toStringAsFixed(2)} (${(balanceAmount.amount / balanceAmount.exchangeRate).toStringAsFixed(2)})',
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreditLineCard extends StatefulWidget {
  final CreditLineData creditLine;
  final DateTime? referenceDate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CreditLineCard({
    super.key,
    required this.creditLine,
    this.referenceDate,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  CreditLineCardState createState() => CreditLineCardState();
}

class CreditLineCardState extends State<CreditLineCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final symbol = widget.creditLine.currencySymbol;
    final creditBalance = widget.creditLine.creditLedger.getCurrentBalance();
    final interestBalance =
        widget.creditLine.interestLedger.getCurrentBalance();
    final totalBalance = creditBalance + interestBalance;
    final creditEntries = widget.creditLine.creditLedger.ledgerEntries;
    final interestEntries = widget.creditLine.interestLedger.ledgerEntries;
    final dates = resolveCreditLineDates(
      closingDay: widget.creditLine.closingDay,
      dueDay: widget.creditLine.dueDay,
      referenceDate: widget.referenceDate,
    );
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onLongPressStart: (details) => _showEditDeleteMenu(
        context: context,
        details: details,
        onEdit: widget.onEdit,
        onDelete: widget.onDelete,
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                title: Text(widget.creditLine.name),
                subtitle: Text(
                  'Closing: ${formatCreditLineDate(dates.closingDate)} • Due: ${formatCreditLineDate(dates.dueDate)}',
                ),
                trailing: Text(
                  '$symbol${totalBalance.toStringAsFixed(2)}',
                  style: textTheme.titleMedium,
                ),
              ),
              if (_isExpanded)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      Text(
                        'Credit Ledger ($symbol${creditBalance.toStringAsFixed(2)})',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      if (creditEntries.isEmpty)
                        const Text('No credit entries')
                      else
                        ...creditEntries.map(
                          (entry) => Text(
                            '${entry.concept}: $symbol${entry.amount.toStringAsFixed(2)}',
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'Interest Ledger ($symbol${interestBalance.toStringAsFixed(2)})',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      if (interestEntries.isEmpty)
                        const Text('No interest entries')
                      else
                        ...interestEntries.map(
                          (entry) => Text(
                            '${formatCreditLineDate(entry.date)}: $symbol${entry.amount.toStringAsFixed(2)}',
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
