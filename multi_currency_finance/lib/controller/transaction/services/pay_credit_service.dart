import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/common/uuid/uuid_generator.dart';
import 'package:multi_currency_finance/model/account/entities/balance_amount.dart';
import 'package:multi_currency_finance/model/account/repository/account_repository.interface.dart';
import 'package:multi_currency_finance/model/common/result/result.dart';
import 'package:multi_currency_finance/model/credit/entities/credit_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/entities/interest_ledger_entry.dart';
import 'package:multi_currency_finance/model/credit/repositories/credit_line_repository.interdace.dart';
import 'package:multi_currency_finance/model/currency/repository/currency_repository.interface.dart';
import 'package:multi_currency_finance/model/transaction/repository/transaction_repository.interface.dart';
import 'package:multi_currency_finance/model/transaction/structures/transaction_type.dart';
import 'package:multi_currency_finance/model/transaction/transaction.dart';

class PayCreditService implements IService<PayCreditRequest, PayCreditResponse> {
  final ICreditLineRepository _creditLineRepository;
  final ITransactionRepository _transactionRepository;
  final IAccountRepository _accountRepository;
  final ICurrencyRepository _currencyRepository;

  PayCreditService({
    required ICreditLineRepository creditLineRepository,
    required ITransactionRepository transactionRepository,
    required IAccountRepository accountRepository,
    required ICurrencyRepository currencyRepository
  }) :
    _creditLineRepository = creditLineRepository,
    _transactionRepository = transactionRepository,
    _accountRepository = accountRepository,
    _currencyRepository = currencyRepository;

  @override
  Future<Result<PayCreditResponse>> execute(PayCreditRequest params) async {
    final payingAccountResult = await _accountRepository.findById(params.payingAccount);

    if (payingAccountResult.isError) return Result.failure(payingAccountResult.error);

    final payedCreditLineResult = await _creditLineRepository.findById(params.payedCreditLineId);

    if (payedCreditLineResult.isError) return Result.failure(payedCreditLineResult.error);

    final creditCurrencyResult = await _currencyRepository.findById(payedCreditLineResult.value.currencyId);

    final payingAccountRollback = payingAccountResult.value.clone();
    final payingBalance = payingAccountResult.value.withdraw(params.amountPayedOff);

    late final double exchangeRate;
    if (creditCurrencyResult.value.isMain) {
      exchangeRate = 1.0;
    } else {
      double convertedPayingBalance = 0;
      for (final subBalance in payingBalance) {
        convertedPayingBalance += subBalance.amount / subBalance.exchangeRate;
      }

      exchangeRate = (params.amountPayedOff / convertedPayingBalance);
    }

    final creditPayment = payedCreditLineResult.value.payOff(params.amountPayedOff);
    double totalInterest = 0;
    for (final interest in creditPayment.payedInterest) {
      totalInterest += interest.amount;
    }
    
    String? interestTransactionId;
    if (totalInterest > 0) {
      interestTransactionId = UuidGenerator.instance.v4();

      await _transactionRepository.save(
        Transaction(
          id: interestTransactionId, 
          transactionType: TransactionType.Withdrawal,
          date: DateTime.now(),
          currencyId: payingAccountResult.value.currencyId, 
          transactedAmount: [BalanceAmount(amount: totalInterest, exchangeRate: exchangeRate)],
          description: "Interest",
          relatedAccountId: params.payingAccount
        )
      );
    }
    
    List<String> creditWithdrawalIds = [];
    for (final credit in creditPayment.payedCredit) {
      final paymentTransactionId = UuidGenerator.instance.v4();

      late String? categoryId;

      final originalTransaction = await _transactionRepository.findById(credit.transactionId);
      
      if (!originalTransaction.isError) {
        categoryId = originalTransaction.value.categoryId;
      }

      await _transactionRepository.registerCreditPayment(credit.transactionId, paymentTransactionId);

      final creditPaymentTransactionResult = await _transactionRepository.save(
        Transaction(
          id: paymentTransactionId,
          transactionType: TransactionType.Withdrawal,
          categoryId: categoryId,
          date: DateTime.now(), 
          currencyId: payingAccountResult.value.currencyId, 
          transactedAmount: [BalanceAmount(amount: credit.amount, exchangeRate: exchangeRate)],
          description: "Credit Payment: ${credit.concept}",
          relatedAccountId: params.payingAccount
        )
      );

      if (creditPaymentTransactionResult.isError) {
        for (final id in creditWithdrawalIds) {
          await _transactionRepository.delete(id);
        }

        return Result.failure(creditPaymentTransactionResult.error);
      }

      creditWithdrawalIds.add(paymentTransactionId);
    }

    final payingAccountSaveResult = await _accountRepository.save(payingAccountResult.value);

    if (payingAccountSaveResult.isError) {
      for (final id in creditWithdrawalIds) {
        await _transactionRepository.delete(id);
      }

      return Result.failure(payingAccountSaveResult.error);
    }

    final payedCreditSaveResult = await _creditLineRepository.save(payedCreditLineResult.value);

    if (payedCreditSaveResult.isError) {
      for (final id in creditWithdrawalIds) {
        await _transactionRepository.delete(id);
      }

      await _accountRepository.save(payingAccountRollback);

      return Result.failure(payedCreditSaveResult.error);
    }


    return Result.success(
      PayCreditResponse(
        payedInterest: creditPayment.payedInterest,
        payedCredit: creditPayment.payedCredit
      )
    );
  }
}

class PayCreditRequest {
  final String payingAccount;
  final String payedCreditLineId;
  final double amountPayedOff;

  PayCreditRequest({
    required this.payingAccount,
    required this.payedCreditLineId,
    required this.amountPayedOff
  });

}

class PayCreditResponse {
  final List<InterestLedgerEntry> payedInterest;
  final List<CreditLedgerEntry> payedCredit;

  PayCreditResponse({
    required this.payedInterest,
    required this.payedCredit
  });
  
}