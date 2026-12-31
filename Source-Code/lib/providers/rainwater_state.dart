import 'package:material_ui/material_ui.dart';

import '../core/rainwater_constants.dart';
import '../models/rainwater_calculation.dart';
import '../services/history_storage_service.dart';

/// Shared application state for calculations, units, and theme preference.
class RainwaterState extends ChangeNotifier {
  RainwaterState({HistoryStorageService? storage})
      : _storage = storage ?? HistoryStorageService();

  final HistoryStorageService _storage;

  final List<RainwaterCalculation> _history = [];
  MeasurementUnit _unit = MeasurementUnit.metric;
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;

  List<RainwaterCalculation> get history => List.unmodifiable(_history);
  MeasurementUnit get unit => _unit;
  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;

  double get totalHarvestableLiters =>
      _history.fold<double>(0, (sum, item) => sum + item.harvestableLiters);

  RainwaterCalculation? get latestCalculation =>
      _history.isEmpty ? null : _history.first;

  Future<void> initialize() async {
    if (_isLoaded) return;
    final loaded = await _storage.loadHistory();
    _history
      ..clear()
      ..addAll(loaded);
    _isLoaded = true;
    notifyListeners();
  }

  void setUnit(MeasurementUnit newUnit) {
    if (_unit == newUnit) return;
    _unit = newUnit;
    notifyListeners();
  }

  void cycleThemeMode() {
    _themeMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    notifyListeners();
  }

  Future<void> addCalculation(RainwaterCalculation calculation) async {
    _history.insert(0, calculation);
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> removeCalculation(String id) async {
    _history.removeWhere((item) => item.id == id);
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    await _storage.clearHistory();
  }
}
