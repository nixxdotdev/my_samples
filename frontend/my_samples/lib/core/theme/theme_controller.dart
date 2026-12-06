import 'package:flutter/material.dart';
import 'package:my_samples/core/storage/local_storage_service.dart';
import 'package:my_samples/core/theme/app_color_palette.dart';

/// Manages the active user-selected color theme and persists it locally.
class ThemeController extends ChangeNotifier {
  static final ThemeController _instance = ThemeController._internal();
  factory ThemeController() => _instance;
  ThemeController._internal();

  final LocalStorageService _storage = LocalStorageService();

  AppColorPalette _palette = AppColorPalette.deepMarine;
  bool _isInitialized = false;

  AppColorPalette get palette => _palette;
  String get currentThemeId => _palette.id;
  List<AppColorPalette> get availableThemes => AppColorPalette.presets;

  /// Load previously saved theme preference from local storage.
  Future<void> init() async {
    if (_isInitialized) return;
    await _storage.init();
    final savedId = _storage.getThemeId();
    _palette = AppColorPalette.byId(savedId);
    _isInitialized = true;
    notifyListeners();
  }

  /// Switch to a new theme palette and persist the choice.
  Future<void> setTheme(String themeId) async {
    final nextPalette = AppColorPalette.byId(themeId);
    if (nextPalette.id == _palette.id) return;
    _palette = nextPalette;
    notifyListeners();
    await _storage.saveThemeId(nextPalette.id);
  }

  @visibleForTesting
  void resetForTesting() {
    _isInitialized = false;
    _palette = AppColorPalette.deepMarine;
    notifyListeners();
  }
}
