import 'package:flutter/material.dart';

String formatCreditLineDate(DateTime date) {
  final local = date.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

({DateTime closingDate, DateTime dueDate}) resolveCreditLineDates({
  required int closingDay,
  required int dueDay,
  DateTime? referenceDate,
}) {
  final now = (referenceDate ?? DateTime.now()).toLocal();
  final closingDate = DateTime(now.year, now.month, closingDay);
  final dueMonth = dueDay < closingDay ? now.month + 1 : now.month;
  final dueDate = DateTime(now.year, dueMonth, dueDay);
  return (closingDate: closingDate, dueDate: dueDate);
}

class CreditLineDayDropdown extends StatelessWidget {
  final String labelText;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? Function(int?)? validator;

  const CreditLineDayDropdown({
    super.key,
    required this.labelText,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  static final List<int> _validDays = List<int>.generate(28, (i) => i + 1);

  @override
  Widget build(BuildContext context) {
    final safeValue =
        (value != null && value! >= 1 && value! <= 28) ? value : null;

    return DropdownButtonFormField<int>(
      initialValue: safeValue,
      decoration: InputDecoration(labelText: labelText),
      items: _validDays
          .map(
            (day) => DropdownMenuItem<int>(
              value: day,
              child: Text(day.toString()),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}
