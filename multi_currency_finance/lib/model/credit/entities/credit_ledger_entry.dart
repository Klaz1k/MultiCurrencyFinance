class CreditLedgerEntry {
  final String concept;
  final String transactionId;
  double _amount;

  double get amount => _amount;

  CreditLedgerEntry({required this.concept, required this.transactionId, required double amount}) :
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

    return (remainder: amount - amountReduced, reducedCredit: CreditLedgerEntry(concept: this.concept, transactionId: this.transactionId, amount: amountReduced));
  }

  bool equals(CreditLedgerEntry other) {
    return (this.concept == other.concept) && (this.transactionId == other.transactionId) && (this._amount == other.amount);
  }
}