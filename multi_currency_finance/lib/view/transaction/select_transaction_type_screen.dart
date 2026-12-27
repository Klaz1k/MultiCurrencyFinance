import 'package:flutter/material.dart';
import 'package:multi_currency_finance/view/transaction/make_deposit_screen.dart';
import 'package:multi_currency_finance/view/transaction/make_transfer_screen.dart';
import 'package:multi_currency_finance/view/transaction/make_withdrawal_screen.dart';
import 'package:multi_currency_finance/view/transaction/pay_credit_screen.dart';
import 'package:multi_currency_finance/view/transaction/use_credit_screen.dart';

class SelectTransactionTypeScreen extends StatelessWidget {

  const SelectTransactionTypeScreen({
    super.key
  });

  void _navigateTo(BuildContext context, WidgetBuilder builder) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: builder),
    ).then((result) {
      if (result == true && context.mounted) {
        Navigator.pop(context, true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Transaction Type')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () => _navigateTo(
                context,
                (_) => const MakeDepositScreen(),
              ),
              child: const Text('Deposit'),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () => _navigateTo(
                context,
                (_) => const MakeWithdrawalScreen(),
              ),
              child: const Text('Withdrawal'),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () => _navigateTo(
                context,
                (_) => const MakeTransferScreen(),
              ),
              child: const Text('Transfer'),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () => _navigateTo(
                context,
                (_) => const UseCreditScreen(),
              ),
              child: const Text('Use Credit'),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () => _navigateTo(
                context,
                (_) => const PayCreditScreen(),
              ),
              child: const Text('Pay Credit'),
            ),
          ],
        ),
      ),
    );
  }
}
