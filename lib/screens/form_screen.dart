import 'package:material_ui/material_ui.dart' hide Simulation;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../services/mortgage_calculator.dart';
import '../services/number_format.dart';
import '../services/simulation_store.dart';
import '../widgets/design.dart';
import 'detail_screen.dart';

class SimulationFormScreen extends StatefulWidget {
  const SimulationFormScreen({this.initial, super.key});

  final Simulation? initial;

  @override
  State<SimulationFormScreen> createState() => _SimulationFormScreenState();
}

class _SimulationFormScreenState extends State<SimulationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _downPayment;
  late final TextEditingController _interest;
  late final TextEditingController _income;
  int? _term;
  bool _submitted = false;
  bool _working = false;
  String? _error;

  bool get _editing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _name = TextEditingController(text: initial?.name);
    _price = _amountController(initial?.housePrice);
    _downPayment = _amountController(initial?.downPayment);
    _income = _amountController(initial?.monthlyIncome);
    _interest = TextEditingController(
      text: initial?.annualInterest
          .toString()
          .replaceAll('.', ',')
          .replaceFirst(RegExp(r',0$'), ''),
    );
    _term = initial?.termYears;
  }

  TextEditingController _amountController(int? amount) => TextEditingController(
    text: amount == null ? null : groupedRupiah(amount),
  );

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _downPayment.dispose();
    _interest.dispose();
    _income.dispose();
    super.dispose();
  }

  int? _parseAmount(String? input) =>
      int.tryParse((input ?? '').replaceAll('.', ''));
  double? _parseRate(String? input) =>
      double.tryParse((input ?? '').replaceAll(',', '.'));

  Future<void> _submit() async {
    if (_working) return;
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final housePrice = _parseAmount(_price.text)!;
    final name = _name.text.trim();
    final simulation = Simulation(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.isEmpty ? 'Rumah ${groupedRupiah(housePrice)}' : name,
      housePrice: housePrice,
      downPayment: _parseAmount(_downPayment.text)!,
      termYears: _term!,
      annualInterest: _parseRate(_interest.text)!,
      monthlyIncome: _parseAmount(_income.text)!,
    );
    final formRoute = ModalRoute.of(context);
    setState(() => _working = true);
    if (!_editing) {
      final store = context.read<SimulationStore>();
      await pushMortgagePage(
        context,
        (_) => DetailScreen(simulation: simulation, isDraft: true),
      );
      if (!mounted || formRoute?.isCurrent != true) return;
      if (store.simulations.any((item) => item.id == simulation.id)) {
        Navigator.of(context).pop();
      } else {
        setState(() => _working = false);
      }
      return;
    }

    final saved = await context.read<SimulationStore>().save(simulation);
    if (!mounted || formRoute?.isCurrent != true) return;
    if (saved) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _working = false;
      _error = 'Perubahan gagal disimpan. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = _editing ? 'Ubah simulasi' : 'Buat simulasi';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          child: ListView(
            padding: contentPadding,
            children: [
              MotionReveal(child: PageTitle(title)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                maxLength: 48,
                decoration: const InputDecoration(
                  labelText: 'Nama simulasi (opsional)',
                  hintText: 'Contoh: Rumah pertama',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              _moneyField(
                'Harga rumah',
                _price,
                validator: MortgageCalculator.validateHousePrice,
              ),
              const SizedBox(height: 16),
              _moneyField(
                'Uang muka (DP)',
                _downPayment,
                helper:
                    'Minimal ${MortgageCalculator.minimumDownPaymentPercent}% dari harga rumah',
                validator: (value) => MortgageCalculator.validateDownPayment(
                  value,
                  _parseAmount(_price.text),
                ),
              ),
              const SizedBox(height: 16),
              _termField(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _interest,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    return RegExp(r'^-?[0-9]*[,.]?[0-9]*$')
                            .hasMatch(newValue.text)
                        ? newValue
                        : oldValue;
                  }),
                  LengthLimitingTextInputFormatter(14),
                ],
                decoration: const InputDecoration(
                  labelText: 'Bunga per tahun',
                  hintText: 'Contoh: 7,5',
                  suffixText: '%',
                ),
                validator: (text) => MortgageCalculator.validateInterest(
                  _parseRate(text),
                  housePrice: _parseAmount(_price.text),
                ),
              ),
              const SizedBox(height: 16),
              _moneyField(
                'Penghasilan per bulan',
                _income,
                validator: MortgageCalculator.validateIncome,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _working ? null : _submit,
                child: Text(_editing ? 'Simpan perubahan' : 'Hitung angsuran'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _termField() {
    return DropdownButtonFormField<int>(
      initialValue: _term,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Tenor',
        hintText: 'Pilih tahun',
      ),
      items: [
        for (
          var year = MortgageCalculator.minimumTermYears;
          year <= MortgageCalculator.maximumTermYears;
          year++
        )
          DropdownMenuItem(value: year, child: Text('$year tahun')),
      ],
      onChanged: (value) => _term = value,
      validator: MortgageCalculator.validateTerm,
    );
  }

  Widget _moneyField(
    String label,
    TextEditingController controller, {
    required String? Function(int?) validator,
    String? helper,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: const [_RupiahInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        prefixText: 'Rp ',
        helperText: helper,
      ),
      validator: (text) => validator(_parseAmount(text)),
    );
  }
}

class _RupiahInputFormatter extends TextInputFormatter {
  const _RupiahInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final nonDigits = RegExp(r'[^0-9]');
    final input = newValue.text.trim();
    if (!RegExp(r'^-?[0-9. ]*$').hasMatch(input)) return oldValue;
    final digits = input.replaceAll(nonDigits, '');
    if (input == '-') return newValue;
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > 15) return oldValue;
    final formatted = groupedRupiah(
      int.parse(input.startsWith('-') ? '-$digits' : digits),
    );
    if (!newValue.selection.isValid) {
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    final right = newValue.text.substring(newValue.selection.extentOffset);
    var digitsRemaining = right.replaceAll(nonDigits, '').length;
    var cursor = formatted.length;
    while (digitsRemaining > 0 && cursor > 0) {
      cursor--;
      if (formatted[cursor] != '.' && formatted[cursor] != '-') {
        digitsRemaining--;
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
