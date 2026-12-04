import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _key = 'themeMode';

  ThemeMode _themeMode = ThemeMode.system;
  bool _disposed = false;
  bool _changedByUser = false;
  Future<SharedPreferences>? _preferences;

  ThemeMode get themeMode => _themeMode;

  Future<SharedPreferences> get _prefs =>
      _preferences ??= SharedPreferences.getInstance();

  Future<void> init() async {
    final prefs = await _prefs;
    if (_disposed || _changedByUser) return;

    final storedMode = prefs.getString(_key);
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == storedMode,
      orElse: () => ThemeMode.system,
    );
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _changedByUser = true;
    _themeMode = mode;
    notifyListeners();

    final prefs = await _prefs;
    if (_themeMode != mode) return;
    await prefs.setString(_key, mode.name);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
