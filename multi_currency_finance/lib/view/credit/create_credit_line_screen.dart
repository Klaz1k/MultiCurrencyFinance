import 'package:flutter/material.dart';
import 'package:multi_currency_finance/controller/common/services/service.interface.dart';
import 'package:multi_currency_finance/controller/credit/repository/hive/hive_credit_line_repository.dart';
import 'package:multi_currency_finance/controller/credit/services/create_credit_line_service.dart';
import 'package:multi_currency_finance/controller/currency/entities/currency_data.dart';
import 'package:multi_currency_finance/controller/currency/repository/hive/hive_currency_repository.dart';
import 'package:multi_currency_finance/controller/currency/services/get_all_currencies_service.dart';
import 'package:multi_currency_finance/view/credit/widgets/credit_line_day_field.dart';
import 'package:multi_currency_finance/view/currency/create_currency_screen.dart';

class CreateCreditLineScreen extends StatefulWidget {
  final IService<GetAllCurrenciesRequest, GetAllCurrenciesResponse>?
      getAllCurrenciesService;
  final IService<CreateCreditLineRequest, CreateCreditLineResponse>?
      createCreditLineService;

  const CreateCreditLineScreen({
    super.key,
    this.getAllCurrenciesService,
    this.createCreditLineService,
  });

  @override
  CreateCreditLineScreenState createState() => CreateCreditLineScreenState();
}

class CreateCreditLineScreenState extends State<CreateCreditLineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  late final IService<GetAllCurrenciesRequest, GetAllCurrenciesResponse>
      _getAllCurrenciesService;
  late final IService<CreateCreditLineRequest, CreateCreditLineResponse>
      _createCreditLineService;

  List<CurrencyData> _currencies = [];
  CurrencyData? _selectedCurrency;
  int? _closingDay;
  int? _dueDay;
  bool _isLoadingCurrencies = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _getAllCurrenciesService = widget.getAllCurrenciesService ??
        GetAllCurrenciesService(
          currencyRepository: HiveCurrencyRepository.instance,
        );
    _createCreditLineService = widget.createCreditLineService ??
        CreateCreditLineService(
          creditLineRepository: HiveCreditLineRepository.instance,
          currencyRepository: HiveCurrencyRepository.instance,
        );

    _fetchCurrencies();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrencies() async {
    try {
      final currenciesResult =
          await _getAllCurrenciesService.execute(GetAllCurrenciesRequest());

      if (!mounted) return;

      if (currenciesResult.isError) {
        setState(() {
          _isLoadingCurrencies = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(currenciesResult.error.runtimeType.toString()),
            duration: Durations.medium2,
          ),
        );
        return;
      }

      setState(() {
        _currencies = currenciesResult.value.currencies;
        if (_selectedCurrency != null &&
            !_currencies.any((c) => c.id == _selectedCurrency!.id)) {
          _selectedCurrency = null;
        }
        _isLoadingCurrencies = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingCurrencies = false;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final createResult = await _createCreditLineService.execute(
      CreateCreditLineRequest(
        name: _nameController.text.trim(),
        currencyId: _selectedCurrency!.id,
        closingDay: _closingDay!,
        dueDay: _dueDay!,
      ),
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (createResult.isError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Credit line could not be created')),
      );
      return;
    }

    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Credit line successfully created')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Credit Line')),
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
              _isLoadingCurrencies
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<CurrencyData>(
                            decoration:
                                const InputDecoration(labelText: 'Currency'),
                            initialValue: _selectedCurrency,
                            items: _currencies.map((currency) {
                              return DropdownMenuItem<CurrencyData>(
                                value: currency,
                                child: Text(currency.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCurrency = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a currency';
                              }
                              return null;
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          tooltip: 'Create new currency',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CreateCurrencyScreen(),
                              ),
                            ).then((result) {
                              if (result == true) {
                                _fetchCurrencies();
                              }
                            });
                          },
                        ),
                      ],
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
                    : const Text('Create Credit Line'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
