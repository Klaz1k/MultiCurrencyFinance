class InterestLedgerEntry {
  final DateTime date;
  double _amount;

  double get amount => _amount;

  InterestLedgerEntry({
    required this.date,
    required double amount
  }) :
    _amount = amount;

  ({double remainder, InterestLedgerEntry reducedInterest}) reduce(double amount) {
    double amountReduced = 0;

    if (amount >= this._amount) {
      amountReduced = this._amount;
      this._amount = 0;
    } else {
      amountReduced = amount;
      this._amount -= amount;
    }

    return (remainder: amount - amountReduced, reducedInterest: InterestLedgerEntry(date: this.date, amount: amountReduced));
  }

  bool equals(InterestLedgerEntry other) {
    return (this.date == other.date) && (this._amount == other.amount);
  }
}