import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multi_currency_finance/controller/account/services/delete_account_service.dart';
import 'package:multi_currency_finance/controller/account/services/get_all_accounts_service.dart';
import 'package:multi_currency_finance/controller/credit/services/create_credit_line_service.dart';
import 'package:multi_currency_finance/controller/credit/services/delete_credit_line_service.dart';
import 'package:multi_currency_finance/controller/credit/services/edit_credit_line_service.dart';
import 'package:multi_currency_finance/controller/credit/services/get_all_credit_lines_service.dart';
import 'package:multi_currency_finance/controller/currency/entities/currency_data.dart';
import 'package:multi_currency_finance/controller/currency/services/get_all_currencies_service.dart';
import 'package:multi_currency_finance/model/account/account.dart';
import 'package:multi_currency_finance/model/account/entities/balance.dart';
import 'package:multi_currency_finance/model/account/entities/balance_amount.dart';
import 'package:multi_currency_finance/model/account/repository/account_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/credit_line.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';
import 'package:multi_currency_finance/model/currency/currency.dart';
import 'package:multi_currency_finance/model/currency/repository/currency_repository.interface.dart';
import 'package:multi_currency_finance/view/account/accounts_screen.dart';
import 'package:multi_currency_finance/view/credit/create_credit_line_screen.dart';

class _InMemoryCurrencyRepository implements ICurrencyRepository {
  final Map<String, Currency> _store = {};

  _InMemoryCurrencyRepository(List<Currency> initial) {
    for (final c in initial) {
      _store[c.id] = c;
    }
  }

  @override
  Future<Result<int>> clear() async {
    final len = _store.length;
    _store.clear();
    return Result.success(len);
  }

  @override
  Future<Result<String>> delete(String id) async {
    if (!_store.containsKey(id)) return Result.failure(StateError('Not found'));
    _store.remove(id);
    return Result.success(id);
  }

  @override
  Future<Result<List<Currency>>> findAll(int? page, int? perPage) async {
    final list = _store.values.map((c) => c.clone()).toList();
    if (page == null || perPage == null) return Result.success(list);
    return Result.success(list.skip(page * perPage).take(perPage).toList());
  }

  @override
  Future<Result<Currency>> findById(String id) async {
    final item = _store[id];
    if (item == null) return Result.failure(StateError('Not found'));
    return Result.success(item.clone());
  }

  @override
  Future<Result<Currency>> findMainCurrency() async {
    final main = _store.values.where((c) => c.isMain).firstOrNull;
    if (main == null) return Result.failure(StateError('No main currency'));
    return Result.success(main.clone());
  }

  @override
  Future<Result<String>> save(Currency entity) async {
    _store[entity.id] = entity.clone();
    return Result.success(entity.id);
  }
}

class _InMemoryAccountRepository implements IAccountRepository {
  final Map<String, Account> _store = {};

  _InMemoryAccountRepository(List<Account> initial) {
    for (final a in initial) {
      _store[a.id] = a;
    }
  }

  @override
  Future<Result<int>> clear() async {
    final len = _store.length;
    _store.clear();
    return Result.success(len);
  }

  @override
  Future<Result<String>> delete(String id) async {
    if (!_store.containsKey(id)) return Result.failure(StateError('Not found'));
    _store.remove(id);
    return Result.success(id);
  }

  @override
  Future<Result<List<Account>>> findAll(int? page, int? perPage) async {
    final list = _store.values.map((a) => a.clone()).toList();
    if (page == null || perPage == null) return Result.success(list);
    return Result.success(list.skip(page * perPage).take(perPage).toList());
  }

  @override
  Future<Result<Account>> findById(String id) async {
    final item = _store[id];
    if (item == null) return Result.failure(StateError('Not found'));
    return Result.success(item.clone());
  }

  @override
  Future<Result<String>> save(Account entity) async {
    _store[entity.id] = entity.clone();
    return Result.success(entity.id);
  }
}

class _InMemoryCreditLineRepository implements ICreditLineRepository {
  final Map<String, CreditLine> _store = {};

  _InMemoryCreditLineRepository(List<CreditLine> initial) {
    for (final c in initial) {
      _store[c.id] = c;
    }
  }

  @override
  Future<Result<int>> clear() async {
    final len = _store.length;
    _store.clear();
    return Result.success(len);
  }

  @override
  Future<Result<String>> delete(String id) async {
    if (!_store.containsKey(id)) return Result.failure(StateError('Not found'));
    _store.remove(id);
    return Result.success(id);
  }

  @override
  Future<Result<List<CreditLine>>> findAll(int? page, int? perPage) async {
    final list = _store.values.map((c) => c.clone()).toList();
    if (page == null || perPage == null) return Result.success(list);
    return Result.success(list.skip(page * perPage).take(perPage).toList());
  }

  @override
  Future<Result<CreditLine>> findById(String id) async {
    final item = _store[id];
    if (item == null) return Result.failure(StateError('Not found'));
    return Result.success(item.clone());
  }

  @override
  Future<Result<String>> save(CreditLine entity) async {
    _store[entity.id] = entity.clone();
    return Result.success(entity.id);
  }
}

void main() {
  late _InMemoryCurrencyRepository currencyRepo;
  late _InMemoryAccountRepository accountRepo;
  late _InMemoryCreditLineRepository creditLineRepo;

  setUp(() {
    currencyRepo = _InMemoryCurrencyRepository([
      Currency(
        id: 'cur-usd',
        name: 'US Dollar',
        abbreviation: 'USD',
        symbol: '\$',
        isMain: true,
      ),
    ]);

    accountRepo = _InMemoryAccountRepository([
      Account(
        id: 'acc-1',
        name: 'Checking Account',
        currencyId: 'cur-usd',
        balance: Balance(
          balanceQueue: [BalanceAmount(amount: 500.0, exchangeRate: 1.0)],
        ),
      ),
    ]);

    creditLineRepo = _InMemoryCreditLineRepository([
      CreditLine(
        id: 'cl-1',
        name: 'Visa Platinum',
        currencyId: 'cur-usd',
        closingDay: 15,
        dueDay: 28,
        creditLedger: CreditLedger(
          ledgerEntries: [
            CreditLedgerEntry(concept: 'Groceries', amount: 120.50),
            CreditLedgerEntry(concept: 'Flight', amount: 300.00),
          ],
        ),
        interestLedger: InterestLedger(
          ledgerEntries: [
            InterestLedgerEntry(date: DateTime(2026, 12, 1), amount: 15.25),
          ],
        ),
      ),
    ]);
  });

  Widget buildAccountsScreen({DateTime? referenceDate}) {
    return MaterialApp(
      home: AccountsScreen(
        referenceDate: referenceDate ?? DateTime(2026, 12, 14),
        getAllAccountsService: GetAllAccountsService(
          accountRepository: accountRepo,
          currencyRepository: currencyRepo,
        ),
        deleteAccountService: DeleteAccountService(
          accountRepository: accountRepo,
        ),
        getAllCreditLinesService: GetAllCreditLinesService(
          creditLineRepository: creditLineRepo,
          currencyRepository: currencyRepo,
        ),
        deleteCreditLineService: DeleteCreditLineService(
          creditLineRepository: creditLineRepo,
        ),
        createCreditLineService: CreateCreditLineService(
          creditLineRepository: creditLineRepo,
          currencyRepository: currencyRepo,
        ),
        editCreditLineService: EditCreditLineService(
          creditLineRepository: creditLineRepo,
        ),
        getAllCurrenciesService: GetAllCurrenciesService(
          currencyRepository: currencyRepo,
        ),
      ),
    );
  }

  Future<void> selectDayFromDropdown(
    WidgetTester tester,
    String labelText,
    int day,
  ) async {
    final dropdown = find.ancestor(
      of: find.text(labelText),
      matching: find.byType(DropdownButtonFormField<int>),
    );
    await tester.tap(dropdown);
    await tester.pumpAndSettle();

    final menuScrollable = find.byType(Scrollable).last;
    final item = find.descendant(
      of: menuScrollable,
      matching: find.text(day.toString()),
    );
    for (int i = 0; i < 15 && item.evaluate().isEmpty; i++) {
      await tester.drag(menuScrollable, const Offset(0, -150));
      await tester.pumpAndSettle();
    }
    for (int i = 0; i < 15 && item.evaluate().isEmpty; i++) {
      await tester.drag(menuScrollable, const Offset(0, 150));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(item.last);
    await tester.pumpAndSettle();
    await tester.tap(item.last);
    await tester.pumpAndSettle();
  }

  testWidgets(
      'AccountsScreen shows accounts and credit lines in separate sections, displays total balance, resolves closing/due month, and expands ledgers',
      (tester) async {
    await creditLineRepo.save(
      CreditLine(
        id: 'cl-2',
        name: 'Next Month Card',
        currencyId: 'cur-usd',
        closingDay: 20,
        dueDay: 5,
        creditLedger: CreditLedger(ledgerEntries: []),
        interestLedger: InterestLedger(ledgerEntries: []),
      ),
    );

    await tester.pumpWidget(
      buildAccountsScreen(referenceDate: DateTime(2026, 12, 14)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accounts'), findsAtLeastNWidgets(1));
    expect(find.text('Credit Lines'), findsOneWidget);
    expect(find.text('Checking Account'), findsOneWidget);
    expect(find.text('\$500.00'), findsOneWidget);

    expect(find.text('Visa Platinum'), findsOneWidget);
    // Total balance: 120.50 + 300.00 + 15.25 = 435.75
    expect(find.text('\$435.75'), findsOneWidget);
    // dueDay (28) >= closingDay (15) -> both in current month (Dec 2026)
    expect(
      find.text('Closing: 2026-12-15 • Due: 2026-12-28'),
      findsOneWidget,
    );

    // dueDay (5) < closingDay (20) -> due date rolls into following month (Jan 2027)
    expect(find.text('Next Month Card'), findsOneWidget);
    expect(
      find.text('Closing: 2026-12-20 • Due: 2027-01-05'),
      findsOneWidget,
    );

    // Ledger details are initially collapsed
    expect(find.text('Groceries: \$120.50'), findsNothing);
    expect(find.text('2026-12-01: \$15.25'), findsNothing);

    // Tap to expand credit line card
    await tester.tap(find.text('Visa Platinum'));
    await tester.pumpAndSettle();

    expect(find.text('Credit Ledger (\$420.50)'), findsOneWidget);
    expect(find.text('Groceries: \$120.50'), findsOneWidget);
    expect(find.text('Flight: \$300.00'), findsOneWidget);
    expect(find.text('Interest Ledger (\$15.25)'), findsOneWidget);
    expect(find.text('2026-12-01: \$15.25'), findsOneWidget);
  });

  testWidgets('Long-pressing a credit line allows editing it including days',
      (tester) async {
    await tester.pumpWidget(
      buildAccountsScreen(referenceDate: DateTime(2026, 12, 14)),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Visa Platinum'));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Credit Line'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Credit Line Name'),
      'Visa Signature',
    );
    await selectDayFromDropdown(tester, 'Closing Day (1-28)', 22);
    await selectDayFromDropdown(tester, 'Due Day (1-28)', 4);

    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Visa Signature'), findsOneWidget);
    expect(find.text('Visa Platinum'), findsNothing);
    expect(
      find.text('Closing: 2026-12-22 • Due: 2027-01-04'),
      findsOneWidget,
    );
  });

  testWidgets('Long-pressing a credit line allows deleting it',
      (tester) async {
    await tester.pumpWidget(buildAccountsScreen());
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Visa Platinum'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Credit Line'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Visa Platinum'), findsNothing);
    expect(find.text('No credit lines stored yet.'), findsOneWidget);
  });

  testWidgets(
      'CreateCreditLineScreen validates 1-28 days and creates a new credit line',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateCreditLineScreen(
                        getAllCurrenciesService: GetAllCurrenciesService(
                          currencyRepository: currencyRepo,
                        ),
                        createCreditLineService: CreateCreditLineService(
                          creditLineRepository: creditLineRepo,
                          currencyRepository: currencyRepo,
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Submit empty form to trigger validation
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Credit Line'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a credit line name'), findsOneWidget);
    expect(find.text('Please select a currency'), findsOneWidget);
    expect(find.text('Please select a closing day (1-28)'), findsOneWidget);
    expect(find.text('Please select a due day (1-28)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Credit Line Name'),
      'Amex Gold',
    );

    // Select currency
    await tester.tap(find.byType(DropdownButtonFormField<CurrencyData>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US Dollar').last);
    await tester.pumpAndSettle();

    // Verify day dropdowns are bounded to 1-28 (day 29 does not exist)
    await tester.tap(find.ancestor(
      of: find.text('Closing Day (1-28)'),
      matching: find.byType(DropdownButtonFormField<int>),
    ));
    await tester.pumpAndSettle();
    final menuScrollable = find.byType(Scrollable).last;
    final day28 = find.descendant(of: menuScrollable, matching: find.text('28'));
    for (int i = 0; i < 15 && day28.evaluate().isEmpty; i++) {
      await tester.drag(menuScrollable, const Offset(0, -150));
      await tester.pumpAndSettle();
    }
    expect(day28, findsOneWidget);
    expect(find.text('29'), findsNothing);
    final day18 = find.descendant(of: menuScrollable, matching: find.text('18'));
    for (int i = 0; i < 15 && day18.evaluate().isEmpty; i++) {
      await tester.drag(menuScrollable, const Offset(0, 150));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(day18.last);
    await tester.pumpAndSettle();
    await tester.tap(day18.last);
    await tester.pumpAndSettle();

    await selectDayFromDropdown(tester, 'Due Day (1-28)', 6);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Credit Line'));
    await tester.pumpAndSettle();

    final saved = await creditLineRepo.findAll(null, null);
    final created = saved.value.where((c) => c.name == 'Amex Gold').first;
    expect(created.closingDay, 18);
    expect(created.dueDay, 6);
  });

  testWidgets(
      'AccountsScreen FAB opens New Credit Line and refreshes list on creation',
      (tester) async {
    await tester.pumpWidget(
      buildAccountsScreen(referenceDate: DateTime(2026, 12, 14)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Account'), findsOneWidget);
    expect(find.text('New Credit Line'), findsOneWidget);

    await tester.tap(find.text('New Credit Line'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Credit Line Name'),
      'Mastercard Black',
    );
    await tester.tap(find.byType(DropdownButtonFormField<CurrencyData>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US Dollar').last);
    await tester.pumpAndSettle();

    await selectDayFromDropdown(tester, 'Closing Day (1-28)', 25);
    await selectDayFromDropdown(tester, 'Due Day (1-28)', 10);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Credit Line'));
    await tester.pumpAndSettle();

    expect(find.text('Mastercard Black'), findsOneWidget);
    expect(find.text('\$0.00'), findsOneWidget);
    expect(
      find.text('Closing: 2026-12-25 • Due: 2027-01-10'),
      findsOneWidget,
    );
  });
}
