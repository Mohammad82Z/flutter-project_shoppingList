import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// مدیریت تم (روشن/تاریک) و اندازه فونت با SharedPreferences
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;      // وضعیت فعلی تم
  double _fontSize = 16.0;       // اندازه فونت

  ThemeProvider() {
    _loadPrefs();                // بارگذاری تنظیمات ذخیره شده
  }

  bool get isDarkMode => _isDarkMode;
  double get fontSize => _fontSize;

  /// تم روشن با primaryColor و fontSize سفارشی
  ThemeData get lightTheme {
    final base = ThemeData.light();
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(primary: Colors.teal),
      primaryColor: Colors.teal,
      textTheme: _customTextTheme(base.textTheme, Brightness.light),
      cardColor: Colors.white,
    );
  }

  /// تم تیره با primaryColor و fontSize سفارشی
  ThemeData get darkTheme {
    final base = ThemeData.dark();
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(primary: Colors.teal),
      primaryColor: Colors.teal,
      textTheme: _customTextTheme(base.textTheme, Brightness.dark),
      cardColor: Colors.grey[850],
    );
  }

  TextTheme _customTextTheme(TextTheme base, Brightness brightness) {
    // متن‌ها را طوری می‌سازیم که اندازه از fontSize گرفته شود و رنگ از colorScheme تعیین شود
    return base.copyWith(
      titleMedium: base.titleMedium?.copyWith(fontSize: _fontSize + 2),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: _fontSize),
      bodySmall: base.bodySmall?.copyWith(fontSize: _fontSize - 2),
    );
  }

  /// تغییر تم و ذخیره
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _savePrefs();
    notifyListeners();
  }

  /// تغییر اندازه فونت و ذخیره
  void setFontSize(double size) {
    _fontSize = size;
    _savePrefs();
    notifyListeners();
  }

  /// بارگذاری Prefs
  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    _fontSize = prefs.getDouble('fontSize') ?? 16.0;
    notifyListeners();
  }

  /// ذخیره Prefs
  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    await prefs.setDouble('fontSize', _fontSize);
  }
}
