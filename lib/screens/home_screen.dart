import 'package:material_ui/material_ui.dart' hide Simulation;
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../services/mortgage_calculator.dart';
import '../services/number_format.dart';
import '../services/simulation_store.dart';
import '../widgets/design.dart';
import 'compare_screen.dart';
import 'detail_screen.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _currentTab = 0;

  void _openForm() {
    pushMortgagePage(context, (_) => const SimulationFormScreen());
  }

  void _selectDestination(int index) {
    if (index == 1) {
      _openForm();
      return;
    }
    if (_currentTab != index) setState(() => _currentTab = index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                border: Border.all(color: colors.outlineVariant),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.home_work_outlined,
                color: colors.primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Simulasi KPR'),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: MotionReveal(
          key: ValueKey(_currentTab),
          child: _currentTab == 0
              ? _SimulationsList(onCreate: _openForm)
              : CompareScreen(onCreate: _openForm),
        ),
      ),
      bottomNavigationBar: _MortgageNavigation(
        selected: _currentTab,
        onSelect: _selectDestination,
      ),
    );
  }
}

class _SimulationsList extends StatelessWidget {
  const _SimulationsList({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<SimulationStore>();
    final theme = Theme.of(context);
    final items = store.simulations;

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
    return ListView(
      padding: contentPadding,
      children: [
        const PageTitle(
          'Simulasi',
          description: 'Hitung cicilan rumah dan bandingkan pilihan KPR.',
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Buat simulasi'),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Simulasi tersimpan',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${items.length} simulasi',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          const StatePanel(
            icon: Icons.folder_open_outlined,
            title: 'Belum ada simulasi tersimpan',
            message: 'Buat simulasi pertamamu untuk melihat estimasi bulanan.',
          )
        else
          Column(
            children: [
              const Divider(),
              for (final item in items) ...[
                _SimulationTile(simulation: item),
                const Divider(),
              ],
            ],
          ),
      ],
    );
  }
}

class _SimulationTile extends StatelessWidget {
  const _SimulationTile({required this.simulation});

  final Simulation simulation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = const MortgageCalculator().calculate(simulation);
    return InkWell(
      onTap: () => pushMortgagePage(
        context,
        (_) => DetailScreen(simulation: simulation),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    simulation.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${simulation.termYears} tahun, bunga ${percent(simulation.annualInterest)}',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    rupiah(result.monthlyPayment),
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontFeatures: numbers,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text('/ bulan', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right_rounded, size: 20),
          ],
        ),
      ),
    );
  }
}

class _MortgageNavigation extends StatelessWidget {
  const _MortgageNavigation({required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 3),
        child: SizedBox(
          height: 78,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              const Positioned(top: 13, left: 0, right: 0, child: Divider()),
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _NavigationItem(
                        label: 'Simulasi',
                        icon: Icons.home_outlined,
                        selected: selected == 0,
                        onTap: () => onSelect(0),
                      ),
                    ),
                    Expanded(
                      child: _NavigationItem(
                        label: 'Buat',
                        icon: Icons.add_rounded,
                        primary: true,
                        onTap: () => onSelect(1),
                      ),
                    ),
                    Expanded(
                      child: _NavigationItem(
                        label: 'Bandingkan',
                        icon: Icons.compare_arrows_rounded,
                        selected: selected == 2,
                        onTap: () => onSelect(2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final foreground = selected || primary
        ? colors.primary
        : colors.onSurfaceVariant;
    return Semantics(
      selected: primary ? null : selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: primary ? 78 : 62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: Curves.easeOutCubic,
                width: primary ? 54 : 44,
                height: primary ? 54 : 28,
                decoration: BoxDecoration(
                  color: primary
                      ? colors.primary
                      : selected
                      ? colors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(primary ? 27 : 16),
                  border: primary
                      ? Border.all(color: colors.surface, width: 3)
                      : null,
                ),
                child: Icon(
                  icon,
                  size: primary ? 26 : 21,
                  color: primary ? colors.onPrimary : foreground,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style:
                      (theme.textTheme.labelSmall ??
                              const TextStyle(fontSize: 11))
                          .copyWith(
                            color: foreground,
                            fontWeight: selected || primary
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
