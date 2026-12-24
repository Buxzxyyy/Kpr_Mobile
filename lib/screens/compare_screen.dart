import 'package:material_ui/material_ui.dart' hide Simulation;
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../services/mortgage_calculator.dart';
import '../services/number_format.dart';
import '../services/simulation_store.dart';
import '../widgets/design.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({required this.onCreate, super.key});

  final VoidCallback onCreate;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  String? _firstId;
  String? _secondId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SimulationStore>();
    if (store.loading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Memuat simulasi'),
      );
    }
    if (store.loadFailed) {
      return ListView(
        padding: contentPadding,
        children: [
          StatePanel(
            icon: Icons.error_outline,
            title: 'Penyimpanan belum terbuka',
            message: 'Coba lagi untuk melihat simulasi di perangkat ini.',
            action: OutlinedButton(
              onPressed: store.load,
              child: const Text('Coba lagi'),
            ),
          ),
        ],
      );
    }
    final items = store.simulations;
    final first = items.where((item) => item.id == _firstId).firstOrNull;
    final second = items.where((item) => item.id == _secondId).firstOrNull;
    final theme = Theme.of(context);
    return ListView(
      padding: contentPadding,
      children: [
        const PageTitle(
          'Bandingkan',
          description: 'Lihat selisih cicilan dan total bunga.',
        ),
        const SizedBox(height: 20),
        if (items.length < 2)
          StatePanel(
            icon: Icons.compare_arrows_rounded,
            title: 'Perlu dua simulasi',
            message: 'Simpan setidaknya dua simulasi untuk membandingkannya.',
            action: OutlinedButton(
              onPressed: widget.onCreate,
              child: const Text('Buat simulasi'),
            ),
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: _picker(
                  label: 'Simulasi 1',
                  items: items,
                  selected: first,
                  other: second,
                  onChanged: (value) => setState(() => _firstId = value),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _picker(
                  label: 'Simulasi 2',
                  items: items,
                  selected: second,
                  other: first,
                  onChanged: (value) => setState(() => _secondId = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (first != null && second != null)
            MotionReveal(
              key: ValueKey((first.id, second.id)),
              child: _Comparison(first: first, second: second),
            )
          else
            Panel(
              child: Text(
                'Pilih dua simulasi untuk melihat hasilnya.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
        ],
      ],
    );
  }

  Widget _picker({
    required String label,
    required List<Simulation> items,
    required Simulation? selected,
    required Simulation? other,
    required ValueChanged<String?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected?.id,
          isExpanded: true,
          hint: const Text(
            'Pilih',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem(
                value: item.id,
                enabled: item.id != other?.id,
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.first, required this.second});

  final Simulation first;
  final Simulation second;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final left = const MortgageCalculator().calculate(first);
    final right = const MortgageCalculator().calculate(second);
    return LedgerSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hasil perbandingan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          _CompareMetric(
            'Cicilan per bulan',
            rupiah(left.monthlyPayment),
            rupiah(right.monthlyPayment),
          ),
          const Divider(),
          _CompareMetric(
            'Total bunga',
            rupiah(left.totalInterest),
            rupiah(right.totalInterest),
          ),
          const Divider(),
          _CompareMetric(
            'Pokok pinjaman',
            rupiah(left.principal),
            rupiah(right.principal),
          ),
          const Divider(),
          _CompareMetric(
            'Uang muka',
            rupiah(first.downPayment),
            rupiah(second.downPayment),
          ),
          const Divider(),
          _CompareMetric(
            'Tenor',
            '${first.termYears} tahun',
            '${second.termYears} tahun',
          ),
          const Divider(),
          _CompareMetric(
            'Kelayakan',
            left.isEligible ? 'Layak' : 'Tidak layak',
            right.isEligible ? 'Layak' : 'Tidak layak',
          ),
        ],
      ),
    );
  }
}

class _CompareMetric extends StatelessWidget {
  const _CompareMetric(this.label, this.left, this.right);

  final String label;
  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = TextStyle(
      color: theme.colorScheme.primary,
      fontFeatures: numbers,
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  left,
                  textAlign: TextAlign.center,
                  style: valueStyle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  right,
                  textAlign: TextAlign.center,
                  style: valueStyle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
