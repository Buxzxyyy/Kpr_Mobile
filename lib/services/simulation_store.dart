import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/simulation.dart';
import 'mortgage_calculator.dart';

class SimulationStore extends ChangeNotifier {
  SimulationStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _storageKey = 'kpr_simulations_v1';
  final SharedPreferencesAsync _preferences;
  List<Simulation> _simulations = const [];
  bool _loading = false;
  bool _saving = false;
  bool _disposed = false;
  bool _loadFailed = false;

  List<Simulation> get simulations => _simulations;
  bool get loading => _loading;
  bool get saving => _saving;
  bool get loadFailed => _loadFailed;
  bool get canWrite => !_loading && !_saving && !_loadFailed;

  Future<void> load() async {
    if (_loading || _saving) return;
    _loading = true;
    _loadFailed = false;
    _notify();
    try {
      final raw = await _preferences.getString(_storageKey);
      final entries = raw == null ? const [] : jsonDecode(raw) as List<dynamic>;
      final ids = <String>{};
      final simulations = entries.map((entry) {
        final simulation = Simulation.fromMap(
          Map<String, Object?>.from(entry as Map),
        );
        if (simulation.id.isEmpty || !ids.add(simulation.id)) {
          throw const FormatException('ID simulasi tidak valid.');
        }
        const MortgageCalculator().calculate(simulation);
        return simulation;
      });
      _simulations = List.unmodifiable(simulations);
    } on Exception {
      _loadFailed = true;
    } on ArgumentError {
      _loadFailed = true;
    } on TypeError {
      _loadFailed = true;
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<bool> save(Simulation simulation) async {
    final updated = [..._simulations];
    final index = updated.indexWhere((item) => item.id == simulation.id);
    if (index < 0) {
      updated.insert(0, simulation);
    } else {
      updated[index] = simulation;
    }
    return _persist(updated);
  }

  Future<bool> delete(String id) =>
      _persist(_simulations.where((item) => item.id != id).toList());

  Future<bool> _persist(List<Simulation> simulations) async {
    if (!canWrite) return false;
    _saving = true;
    _notify();
    try {
      final raw = jsonEncode(simulations.map((item) => item.toMap()).toList());
      await _preferences.setString(_storageKey, raw);
      _simulations = List.unmodifiable(simulations);
      return true;
    } on Exception {
      return false;
    } finally {
      _saving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
