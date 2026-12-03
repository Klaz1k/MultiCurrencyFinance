class CreditLedgerEntry {
  final String concept;
  double _amount;

  double get amount => _amount;

  CreditLedgerEntry({required this.concept, required double amount}) :
    _amount = amount;

  ({double remainder, CreditLedgerEntry reducedCredit}) reduce(double amount) {
    double amountReduced = 0;

    if (amount >= this._amount) {
      amountReduced = this._amount;
      this._amount = 0;
    } else {
      amountReduced = amount;
      this._amount -= amount;
    }

    return (remainder: amount - amountReduced, reducedCredit: CreditLedgerEntry(concept: this.concept, amount: amountReduced));
  }

  bool equals(CreditLedgerEntry other) {
    return (this.concept == other.concept) && (this._amount == other.amount);
  }
}