import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeMode2 { system, light, dark }

class ThemeController with ChangeNotifier {
  static const _key = 'theme_mode';

  ThemeMode2 _mode = ThemeMode2.system;
  ThemeMode2 get mode => _mode;

  ThemeController() {
    _load();
  }

  // Ánh xạ sang Flutter ThemeMode để dùng trong MaterialApp
  ThemeMode get flutterThemeMode => switch (_mode) {
    ThemeMode2.system => ThemeMode.system,
    ThemeMode2.light  => ThemeMode.light,
    ThemeMode2.dark   => ThemeMode.dark,
  };

  // Tên hiển thị trong Settings
  String get displayName => switch (_mode) {
    ThemeMode2.system => 'Hệ thống',
    ThemeMode2.light  => 'Tắt',
    ThemeMode2.dark   => 'Bật',
  };

  // Đổi từ tên hiển thị (dùng trong SettingsView)
  void setFromDisplayName(String name) {
    final next = switch (name) {
      'Bật'      => ThemeMode2.dark,
      'Tắt'      => ThemeMode2.light,
      _          => ThemeMode2.system,
    };
    _set(next);
  }

  void _set(ThemeMode2 mode) {
    _mode = mode;
    notifyListeners();
    _save();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      _mode = ThemeMode2.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => ThemeMode2.system,
      );
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _mode.name);
  }
}