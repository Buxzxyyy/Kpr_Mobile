import 'package:material_ui/material_ui.dart';

const numbers = [FontFeature.tabularFigures()];
const contentPadding = EdgeInsets.fromLTRB(24, 26, 24, 24);

ThemeData mortgageTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final primary = dark ? const Color(0xFFD6DBD2) : const Color(0xFF323531);
  final surface = dark ? const Color(0xFF242722) : const Color(0xFFFCFCFB);
  final background = dark ? const Color(0xFF1B1D1A) : const Color(0xFFFCFCFB);
  final ink = dark ? const Color(0xFFF0F1EE) : const Color(0xFF252725);
  final muted = dark ? const Color(0xFFBEC2BA) : const Color(0xFF61655F);
  final pale = dark ? const Color(0xFF373C34) : const Color(0xFFE7E9E3);
  final line = dark ? const Color(0xFF41463E) : const Color(0xFFDEDFDB);
  final error = dark ? const Color(0xFFFFB5AE) : const Color(0xFF963C37);
  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: dark ? const Color(0xFF252725) : Colors.white,
        primaryContainer: pale,
        onPrimaryContainer: primary,
        surface: surface,
        outline: dark ? const Color(0xFF6D7369) : const Color(0xFFC8CBC5),
        onSurface: ink,
        onSurfaceVariant: muted,
        outlineVariant: line,
        error: error,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      toolbarHeight: 62,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    dividerTheme: DividerThemeData(color: line, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: pale,
      height: 64,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
      helperMaxLines: 2,
      errorMaxLines: 3,
    ),
  );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {this.description, super.key});

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -1.3,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 6),
          Text(
            description!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class StatePanel extends StatelessWidget {
  const StatePanel({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontFeatures: numbers,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LedgerSection extends StatelessWidget {
  const LedgerSection({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: child,
        ),
      ],
    );
  }
}

Future<void> pushMortgagePage(
  BuildContext context,
  WidgetBuilder builder,
) async {
  // The outgoing route can still receive queued taps before its next paint.
  if (ModalRoute.of(context)?.isCurrent == false) return;
  final route = MediaQuery.disableAnimationsOf(context)
      ? PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => builder(context),
        )
      : MaterialPageRoute<void>(builder: builder);
  await Navigator.of(context).push<void>(route);
}

class MotionReveal extends StatelessWidget {
  const MotionReveal({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    // Keep the same child tree when the system motion preference changes.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 210),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final progress = reduced ? 1.0 : value;
        return Transform.translate(
          offset: Offset(0, 5 * (1 - progress)),
          child: Opacity(opacity: 0.78 + 0.22 * progress, child: child),
        );
      },
      child: child,
    );
  }
}

class MotionMeter extends StatelessWidget {
  const MotionMeter({required this.value, required this.color, super.key});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0).toDouble();
    final track = Theme.of(context).colorScheme.outlineVariant;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (context, shown, _) => LinearProgressIndicator(
          value: shown,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          backgroundColor: track,
          color: color,
        ),
      ),
    );
  }
}
