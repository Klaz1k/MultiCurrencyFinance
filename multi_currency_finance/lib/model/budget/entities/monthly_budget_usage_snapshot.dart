class MonthlyBudgetUsageSnapshot {
  final String id;
  final String expenseCategoryId;
  final DateTime month;
  final double amountAlloted;
  final double usage;
  
  MonthlyBudgetUsageSnapshot({
    required this.id,
    required this.expenseCategoryId,
    required this.month,
    required this.amountAlloted,
    required this.usage
  });
}