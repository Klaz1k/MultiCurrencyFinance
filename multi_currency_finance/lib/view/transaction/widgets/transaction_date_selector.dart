import 'package:flutter/material.dart';
import 'package:multi_currency_finance/view/credit/widgets/credit_line_day_field.dart';

class TransactionDateSelector extends StatefulWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;

  const TransactionDateSelector({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  State<TransactionDateSelector> createState() =>
      _TransactionDateSelectorState();
}

class _TransactionDateSelectorState extends State<TransactionDateSelector> {
  late final TextEditingController _dateController;
  late bool _useToday;

  @override
  void initState() {
    super.initState();
    _useToday = widget.selectedDate == null;
    _dateController = TextEditingController(
      text: widget.selectedDate != null
          ? formatCreditLineDate(widget.selectedDate!)
          : '',
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _dateController.text = formatCreditLineDate(picked);
      widget.onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text("Use today's date"),
          value: _useToday,
          onChanged: (value) {
            final useToday = value ?? true;
            setState(() {
              _useToday = useToday;
              if (useToday) {
                _dateController.clear();
              }
            });
            if (useToday) {
              widget.onDateChanged(null);
            }
          },
        ),
        if (!_useToday) ...[
          const SizedBox(height: 8),
          TextFormField(
            controller: _dateController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Transaction Date',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            onTap: _pickDate,
            validator: (_) {
              if (!_useToday && widget.selectedDate == null) {
                return 'Please select a transaction date';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }
}
