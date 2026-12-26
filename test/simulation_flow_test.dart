import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simulasi_kpr/models/simulation.dart' as model;
import 'package:simulasi_kpr/screens/home_screen.dart';
import 'package:simulasi_kpr/services/simulation_store.dart';
import 'package:simulasi_kpr/widgets/design.dart';

void main() {
  testWidgets('rapid create taps open one form and back restores navigation', (
    tester,
  ) async {
    _phoneViewport(tester);
    await _openApp(tester, _MemoryPreferences());
    final createPosition = tester.getCenter(find.text('Buat'));
    await tester.tapAt(createPosition);
    await tester.tapAt(createPosition);
    await tester.pumpAndSettle();
    expect(find.text('Harga rumah'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);
    await tester.tap(find.text('Bandingkan'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.text('Simulasi').last);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion opens and closes a form without a transition', (
    tester,
  ) async {
    _phoneViewport(tester);
    _reduceMotion(tester);
    await _openApp(tester, _MemoryPreferences());
    await tester.tap(find.text('Buat'));
    await tester.pump();
    final field = find.text('Harga rumah');
    expect(field, findsOneWidget);
    final route = ModalRoute.of(tester.element(field))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'validates, calculates, saves, reopens, edits and deletes a loan',
    (tester) async {
      _phoneViewport(tester);
      final preferences = _MemoryPreferences();
      await _openApp(tester, preferences);
      expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);

      await _tap(tester, find.text('Buat'));
      await _enter(tester, 'Nama simulasi (opsional)', 'Rumah latihan');
      await _enter(tester, 'Harga rumah', '125000000');
      await _enter(tester, 'Uang muka (DP)', '5000000');
      await _tap(tester, find.byType(DropdownButtonFormField<int>));
      await _tap(tester, find.text('10 tahun').hitTestable().last);
      await _enter(tester, 'Bunga per tahun', '12');
      await _enter(tester, 'Penghasilan per bulan', '4000000');
      await _tap(tester, find.text('Hitung angsuran'));

      expect(
        find.text('Uang muka minimal 10% dari harga rumah.'),
        findsOneWidget,
      );
      expect(find.text('Hasil simulasi'), findsNothing);

      await _enter(tester, 'Uang muka (DP)', '25000000');
      await _tap(tester, find.text('Hitung angsuran'));
      expect(find.text('Hasil simulasi'), findsOneWidget);
      expect(find.text('Rp1.434.709'), findsOneWidget);
      expect(find.text('Tidak layak'), findsOneWidget);
      await _tap(tester, find.text('Lihat amortisasi'));
      expect(find.text('Rincian amortisasi'), findsOneWidget);
      expect(find.text('Rp1.000.000'), findsOneWidget);
      expect(find.text('Rp434.709'), findsOneWidget);
      expect(find.text('Rp99.565.291'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Simpan simulasi'));
      await _tap(tester, find.text('Selesai'));
      expect(find.text('Rumah latihan'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await _openApp(tester, preferences);
      await _tap(tester, find.text('Rumah latihan'));
      await _tap(tester, find.text('Ubah simulasi'));
      await _enter(tester, 'Nama simulasi (opsional)', 'Rumah revisi');
      await _tap(tester, find.text('Simpan perubahan'));

      final savedStore = SimulationStore(preferences);
      addTearDown(savedStore.dispose);
      await savedStore.load();
      expect(savedStore.simulations.single.name, 'Rumah revisi');
      expect(find.text('Hasil simulasi'), findsOneWidget);
      final revisedTitle = find.text('Rumah revisi');
      await _reveal(tester, revisedTitle, delta: -160);
      expect(revisedTitle.hitTestable(), findsOneWidget);

      await _tap(tester, find.text('Hapus'));
      await _tap(tester, find.text('Batal'));
      await _reveal(tester, revisedTitle, delta: -160);
      expect(revisedTitle.hitTestable(), findsOneWidget);
      await _tap(tester, find.text('Hapus'));
      await _tap(tester, find.text('Hapus simulasi'));
      expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await _openApp(tester, preferences);
      expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('comparison requires two distinct saved simulations', (
    tester,
  ) async {
    _phoneViewport(tester);
    final preferences = _MemoryPreferences();
    final store = SimulationStore(preferences);
    await store.load();
    await store.save(_loan('a', 'Rumah A', 10));
    await store.save(_loan('b', 'Rumah B', 20));
    store.dispose();
    await _openApp(tester, preferences);

    await _tap(tester, find.text('Bandingkan'));
    expect(
      find.text('Pilih dua simulasi untuk melihat hasilnya.'),
      findsOneWidget,
    );
    final pickers = find.byType(DropdownButton<String>);
    await _tap(tester, pickers.at(0));
    await _tap(tester, find.text('Rumah A').hitTestable().last);
    final secondPicker = tester.widget<DropdownButton<String>>(pickers.at(1));
    expect(
      secondPicker.items!.singleWhere((item) => item.value == 'a').enabled,
      isFalse,
    );

    await _tap(tester, pickers.at(1));
    await _tap(tester, find.text('Rumah B').hitTestable().last);
    expect(find.text('Hasil perbandingan'), findsOneWidget);
    expect(find.text('Rp1.434.709'), findsOneWidget);
    expect(find.text('Rp1.101.086'), findsOneWidget);
    _reduceMotion(tester);
    await tester.pumpAndSettle();
    expect(tester.widget<DropdownButton<String>>(pickers.first).value, 'a');
    expect(tester.widget<DropdownButton<String>>(pickers.at(1)).value, 'b');
    expect(find.text('Hasil perbandingan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows loading, handles an error, then recovers on retry', (
    tester,
  ) async {
    final pendingRead = Completer<String?>();
    final preferences = _MemoryPreferences();
    preferences.faults.deferredRead = pendingRead.future;
    await _openApp(tester, preferences, settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    preferences.faults.deferredRead = null;
    pendingRead.completeError(Exception('storage read failed'));
    await tester.pumpAndSettle();
    expect(find.text('Penyimpanan belum terbuka'), findsOneWidget);
    await _tap(tester, find.text('Coba lagi'));
    expect(find.text('Belum ada simulasi tersimpan'), findsOneWidget);
  });

  test('a failed write does not remove or overwrite saved records', () async {
    final preferences = _MemoryPreferences();
    final store = SimulationStore(preferences);
    addTearDown(store.dispose);
    final first = _loan('a', 'Rumah A', 10);
    await store.load();
    expect(await store.save(first), isTrue);

    preferences.faults.failWriting = true;
    expect(await store.save(_loan('a', 'Rumah lain', 20)), isFalse);
    expect(await store.delete('a'), isFalse);
    expect(store.simulations.single.toMap(), first.toMap());

    final reopened = SimulationStore(preferences);
    addTearDown(reopened.dispose);
    await reopened.load();
    expect(reopened.simulations.single.toMap(), first.toMap());
  });
}

model.Simulation _loan(String id, String name, int years) => model.Simulation(
  id: id,
  name: name,
  housePrice: 125000000,
  downPayment: 25000000,
  termYears: years,
  annualInterest: 12,
  monthlyIncome: 4000000,
);

void _reduceMotion(WidgetTester tester) {
  final dispatcher = tester.binding.platformDispatcher;
  addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );
}

void _phoneViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openApp(
  WidgetTester tester,
  _MemoryPreferences preferences, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => SimulationStore(preferences)..load(),
      child: MaterialApp(
        theme: mortgageTheme(Brightness.light),
        home: const HomeScreen(),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _reveal(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
    description: 'labeled form field',
  );
  await _reveal(tester, field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _reveal(
  WidgetTester tester,
  Finder target, {
  double delta = 160,
}) async {
  if (target.evaluate().isNotEmpty) {
    await tester.ensureVisible(target);
    return;
  }
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first,
  );
}

class _MemoryPreferences implements SharedPreferencesAsync {
  final _values = <String, String>{};
  final faults = _PreferenceFaults();

  @override
  Future<String?> getString(String key) async {
    final pendingRead = faults.deferredRead;
    if (pendingRead != null) return pendingRead;
    return _values[key];
  }

  @override
  Future<void> setString(String key, String value) async {
    if (faults.failWriting) throw Exception('storage write failed');
    _values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PreferenceFaults {
  Future<String?>? deferredRead;
  bool failWriting = false;
}
