import 'package:flutter/material.dart';
import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/credit/entities/credit_line_data.dart';
import 'package:multi_currency_finance/controller/credit/repository/hive/hive_credit_line_repository.dart';
import 'package:multi_currency_finance/controller/credit/services/edit_credit_line_service.dart';
import 'package:multi_currency_finance/view/credit/widgets/credit_line_day_field.dart';

class EditCreditLineScreen extends StatefulWidget {
  final CreditLineData creditLine;
  final IService<EditCreditLineRequest, EditCreditLineResponse>?
      editCreditLineService;

  const EditCreditLineScreen({
    super.key,
    required this.creditLine,
    this.editCreditLineService,
  });

  @override
  EditCreditLineScreenState createState() => EditCreditLineScreenState();
}

class EditCreditLineScreenState extends State<EditCreditLineScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  late final IService<EditCreditLineRequest, EditCreditLineResponse>
      _editCreditLineService;

  int? _closingDay;
  int? _dueDay;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _editCreditLineService = widget.editCreditLineService ??
        EditCreditLineService(
          creditLineRepository: HiveCreditLineRepository.instance,
        );
    _nameController = TextEditingController(text: widget.creditLine.name);
    _closingDay = (widget.creditLine.closingDay >= 1 &&
            widget.creditLine.closingDay <= 28)
        ? widget.creditLine.closingDay
        : null;
    _dueDay =
        (widget.creditLine.dueDay >= 1 && widget.creditLine.dueDay <= 28)
            ? widget.creditLine.dueDay
            : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final editResult = await _editCreditLineService.execute(
      EditCreditLineRequest(
        creditLineId: widget.creditLine.id,
        name: _nameController.text.trim(),
        dueDay: _dueDay!,
        closingDay: _closingDay!,
      ),
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (editResult.isError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.creditLine.name} could not be edited'),
        ),
      );
      return;
    }

    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.creditLine.name} successfully edited'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Credit Line')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              TextFormField(
                controller: _nameController,
                decoration:
                    const InputDecoration(labelText: 'Credit Line Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a credit line name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CreditLineDayDropdown(
                labelText: 'Closing Day (1-28)',
                value: _closingDay,
                onChanged: (day) {
                  setState(() {
                    _closingDay = day;
                  });
                },
                validator: (day) {
                  if (day == null || day < 1 || day > 28) {
                    return 'Please select a closing day (1-28)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CreditLineDayDropdown(
                labelText: 'Due Day (1-28)',
                value: _dueDay,
                onChanged: (day) {
                  setState(() {
                    _dueDay = day;
                  });
                },
                validator: (day) {
                  if (day == null || day < 1 || day > 28) {
                    return 'Please select a due day (1-28)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
