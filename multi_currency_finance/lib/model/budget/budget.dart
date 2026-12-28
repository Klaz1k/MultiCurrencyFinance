class Budget {
  final String id;
  final String expenseCategoryId;
  final double amount;
  final double usage;
  final DateTime currentMonth;

  Budget({
    required this.id,
    required this.expenseCategoryId,
    required this.amount,
    required this.usage,
    required this.currentMonth
  });
}