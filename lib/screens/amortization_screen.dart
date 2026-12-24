import 'package:material_ui/material_ui.dart';

import '../services/mortgage_calculator.dart';
import '../services/number_format.dart';
import '../widgets/design.dart';

class AmortizationScreen extends StatefulWidget {
  const AmortizationScreen({
    required this.name,
    required this.result,
    super.key,
  });

  final String name;
  final MortgageResult result;

  @override
  State<AmortizationScreen> createState() => _AmortizationScreenState();
}

class _AmortizationScreenState extends State<AmortizationScreen> {
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const labels = ['Bulan', 'Cicilan', 'Bunga', 'Pokok', 'Sisa pokok'];
    final schedule = widget.result.schedule;
    return Scaffold(
      appBar: AppBar(title: const Text('Amortisasi')),
      body: SafeArea(
        child: Padding(
          padding: contentPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MotionReveal(
                child: PageTitle(
                  'Rincian amortisasi',
                  description: widget.name,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${schedule.length} bulan · Geser tabel untuk melihat kolom lain.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, size) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;
                    final minWidth = 660.0 * scale;
                    final width = size.maxWidth < minWidth
                        ? minWidth
                        : size.maxWidth;
                    return Panel(
                      padding: EdgeInsets.zero,
                      child: Scrollbar(
                        controller: _horizontal,
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          controller: _horizontal,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: width,
                            child: Column(
                              children: [
                                _TableRow(values: labels, header: true),
                                const Divider(),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: schedule.length,
                                    padding: const EdgeInsets.only(bottom: 9),
                                    separatorBuilder: (context, index) =>
                                        const Divider(),
                                    itemBuilder: (context, index) {
                                      final row = schedule[index];
                                      return _TableRow(
                                        values: [
                                          '${row.month}',
                                          rupiah(row.payment),
                                          rupiah(row.interest),
                                          rupiah(row.principal),
                                          rupiah(row.balance),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.values, this.header = false});

  final List<String> values;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          for (var index = 0; index < values.length; index++)
            Expanded(
              flex: index == 0 ? 4 : 10,
              child: Text(
                values[index],
                textAlign: index == 0 ? TextAlign.start : TextAlign.end,
                style: TextStyle(
                  fontWeight: header ? FontWeight.w700 : FontWeight.w400,
                  color: header
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  fontFeatures: numbers,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
