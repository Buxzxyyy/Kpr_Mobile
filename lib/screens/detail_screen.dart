import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Simulation;
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../services/mortgage_calculator.dart';
import '../services/number_format.dart';
import '../services/simulation_store.dart';
import '../widgets/design.dart';
import 'amortization_screen.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    required this.simulation,
    this.isDraft = false,
    super.key,
  });

  final Simulation simulation;
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SimulationStore>();
    final stored = store.simulations
        .where((item) => item.id == simulation.id)
        .firstOrNull;
    final item = stored ?? simulation;
    final result = const MortgageCalculator().calculate(item);
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil simulasi')),
      body: SafeArea(
        child: ListView(
          padding: contentPadding,
          children: [
            PageTitle(item.name),
            const SizedBox(height: 16),
            MotionReveal(
              key: ValueKey(result.monthlyPayment),
              child: _PaymentHero(simulation: item, result: result),
            ),
            const SizedBox(height: 12),
            _Eligibility(result: result),
            const SizedBox(height: 12),
            _LoanFacts(simulation: item, result: result),
            const SizedBox(height: 20),
            if (stored == null && isDraft) ...[
              FilledButton.icon(
                onPressed: store.canWrite
                    ? () => _save(context, store, item)
                    : null,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(store.saving ? 'Menyimpan...' : 'Simpan simulasi'),
              ),
              if (store.loadFailed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Penyimpanan belum terbuka. Kembali ke daftar lalu coba lagi.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _showSchedule(context, item, result),
                child: const Text('Lihat amortisasi'),
              ),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Ubah isian'),
                ),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: () => _showSchedule(context, item, result),
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Lihat amortisasi'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: store.canWrite
                          ? () => _edit(context, item)
                          : null,
                      child: const Text('Ubah simulasi'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: store.canWrite
                          ? () => _delete(context, store, item)
                          : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: const Text('Hapus'),
                    ),
                  ),
                ],
              ),
              if (isDraft)
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Selesai'),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            _InterestChart(simulation: item),
          ],
        ),
      ),
    );
  }

  void _showSchedule(
    BuildContext context,
    Simulation item,
    MortgageResult result,
  ) {
    pushMortgagePage(
      context,
      (_) => AmortizationScreen(name: item.name, result: result),
    );
  }

  Future<void> _save(
    BuildContext context,
    SimulationStore store,
    Simulation item,
  ) async {
    final detailRoute = ModalRoute.of(context);
    final success = await store.save(item);
    if (!context.mounted || detailRoute?.isCurrent != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Simulasi disimpan.'
              : 'Gagal menyimpan simulasi. Coba lagi.',
        ),
      ),
    );
  }

  void _edit(BuildContext context, Simulation item) {
    pushMortgagePage(context, (_) => SimulationFormScreen(initial: item));
  }

  Future<void> _delete(
    BuildContext context,
    SimulationStore store,
    Simulation item,
  ) async {
    final detailRoute = ModalRoute.of(context);
    if (detailRoute?.isCurrent != true) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus simulasi?'),
        content: Text('${item.name} akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus simulasi'),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !context.mounted ||
        detailRoute?.isCurrent != true) {
      return;
    }
    final success = await store.delete(item.id);
    if (!context.mounted || detailRoute?.isCurrent != true) return;
    final messenger = ScaffoldMessenger.of(context);
    if (success) Navigator.of(context).popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Simulasi dihapus.'
              : 'Gagal menghapus simulasi. Coba lagi.',
        ),
      ),
    );
  }
}

class _PaymentHero extends StatelessWidget {
  const _PaymentHero({required this.simulation, required this.result});

  final Simulation simulation;
  final MortgageResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estimasi cicilan bulanan',
            style: TextStyle(color: colors.onPrimary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiah(result.monthlyPayment),
              style: theme.textTheme.displaySmall?.copyWith(
                color: colors.onPrimary,
                fontWeight: FontWeight.w800,
                fontFeatures: numbers,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${simulation.termYears} tahun · Bunga ${percent(simulation.annualInterest)} per tahun',
            style: TextStyle(color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _Eligibility extends StatelessWidget {
  const _Eligibility({required this.result});

  final MortgageResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ratio = percent(result.incomeShare * 100);
    final maximum = MortgageCalculator.maximumIncomePercent;
    final statusColor = result.isEligible ? colors.primary : colors.error;
    return LedgerSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kelayakan cicilan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                result.isEligible
                    ? Icons.check_circle_outline
                    : Icons.warning_amber_rounded,
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  result.isEligible ? 'Layak' : 'Tidak layak',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, size) => Stack(
              alignment: Alignment.centerLeft,
              children: [
                MotionMeter(value: result.incomeShare, color: statusColor),
                Positioned(
                  left: size.maxWidth * maximum / 100 - 1,
                  child: Container(
                    width: 2,
                    height: 8,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              Text('$ratio dari penghasilan'),
              Text(
                'Batas $maximum%',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoanFacts extends StatelessWidget {
  const _LoanFacts({required this.simulation, required this.result});

  final Simulation simulation;
  final MortgageResult result;

  @override
  Widget build(BuildContext context) {
    return LedgerSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rincian pinjaman',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          FactRow('Harga rumah', rupiah(simulation.housePrice)),
          const Divider(),
          FactRow('Uang muka', rupiah(simulation.downPayment)),
          const Divider(),
          FactRow('Pokok pinjaman', rupiah(result.principal)),
          const Divider(),
          FactRow('Total bunga', rupiah(result.totalInterest)),
          const Divider(),
          FactRow('Penghasilan per bulan', rupiah(simulation.monthlyIncome)),
        ],
      ),
    );
  }
}

class _InterestChart extends StatelessWidget {
  const _InterestChart({required this.simulation});

  final Simulation simulation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const calculator = MortgageCalculator();
    final totals = {
      for (final term in [10, 15, 20])
        if (MortgageCalculator.validateTerm(term) == null)
          term: calculator.calculate(simulation, termYears: term).totalInterest,
    };
    if (totals.isEmpty) return const SizedBox.shrink();
    final maxValue = totals.values.reduce(math.max);
    return LedgerSection(
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        shape: const Border(),
        collapsedShape: const Border(),
        expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : const AnimationStyle(
                duration: Duration(milliseconds: 230),
                curve: Curves.easeOutCubic,
              ),
        title: Text(
          'Total bunga menurut tenor',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          Text(
            'Pokok dan bunga tahunan sama untuk setiap pilihan.',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          for (final entry in totals.entries) ...[
            FactRow('${entry.key} tahun', rupiah(entry.value)),
            MotionMeter(
              value: maxValue == 0 ? 0 : entry.value / maxValue,
              color: theme.colorScheme.primary,
            ),
          ],
        ],
      ),
    );
  }
}
