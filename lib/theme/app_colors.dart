import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeOption {
  defaultTheme('Default'),
  matcha('Matcha'),
  taro('Taro'),
  strawberry('Strawberry'),
  coklat('Coklat');

  final String label;
  const AppThemeOption(this.label);

  static AppThemeOption fromName(String? name) {
    return AppThemeOption.values.firstWhere(
          (item) => item.name == name,
      orElse: () => AppThemeOption.defaultTheme,
    );
  }
}

class AppThemeController {
  AppThemeController._();

  static const String _storageKey = 'nomnom_active_theme';

  static final ValueNotifier<AppThemeOption> currentTheme =
  ValueNotifier<AppThemeOption>(AppThemeOption.defaultTheme);

  static Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    currentTheme.value = AppThemeOption.fromName(saved);
  }

  static Future<void> setTheme(AppThemeOption option) async {
    currentTheme.value = option;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, option.name);
  }
}

class _ColorPalette {
  final Color coral;
  final Color coralDark;
  final Color amber;
  final Color teal;
  final Color cream;
  final Color brown;
  final Color bgPage;
  final Color cardBg;
  final Color textPrimary;
  final Color textSecondary;
  final Color lavender;
  final Color purple;
  final Color searchBorder;
  final Color recCardBg;
  final Color recIconBox;
  final Color categoryCircle;

  const _ColorPalette({
    required this.coral,
    required this.coralDark,
    required this.amber,
    required this.teal,
    required this.cream,
    required this.brown,
    required this.bgPage,
    required this.cardBg,
    required this.textPrimary,
    required this.textSecondary,
    required this.lavender,
    required this.purple,
    required this.searchBorder,
    required this.recCardBg,
    required this.recIconBox,
    required this.categoryCircle,
  });
}

/// Palet warna dinamis NomNom untuk tema Default, Matcha, Taro, Strawberry, dan Coklat.
class AppColors {
  AppColors._();

  static const _ColorPalette _defaultPalette = _ColorPalette(
    coral: Color(0xFFD85A30),
    coralDark: Color(0xFFB94A24),
    amber: Color(0xFFBA7517),
    teal: Color(0xFF1D9E75),
    cream: Color(0xFFFAEEDA),
    brown: Color(0xFF4A1B0C),
    bgPage: Color(0xFFFBEEDA),
    cardBg: Colors.white,
    textPrimary: Color(0xFF2A140A),
    textSecondary: Color(0xFF7A5C4D),
    lavender: Color(0xFFE4DEF8),
    purple: Color(0xFF6B4FBB),
    searchBorder: Color(0xFFE8734A),
    recCardBg: Color(0xFF6B3416),
    recIconBox: Color(0xFFF5B860),
    categoryCircle: Color(0xFFF2B93E),
  );

  static const _ColorPalette _matchaPalette = _ColorPalette(
    coral: Color(0xFF4F8A5B),
    coralDark: Color(0xFF3A6B44),
    amber: Color(0xFF88A84E),
    teal: Color(0xFF2B8A78),
    cream: Color(0xFFEDF5EA),
    brown: Color(0xFF1E3A24),
    bgPage: Color(0xFFF3F8F1),
    cardBg: Colors.white,
    textPrimary: Color(0xFF1A3320),
    textSecondary: Color(0xFF527058),
    lavender: Color(0xFFDDF0E2),
    purple: Color(0xFF3E7B52),
    searchBorder: Color(0xFF629E6E),
    recCardBg: Color(0xFF294D32),
    recIconBox: Color(0xFFA8D59E),
    categoryCircle: Color(0xFF9AC96B),
  );

  static const _ColorPalette _taroPalette = _ColorPalette(
    coral: Color(0xFF8558B5),
    coralDark: Color(0xFF684094),
    amber: Color(0xFFAE7AC9),
    teal: Color(0xFF5B8FA8),
    cream: Color(0xFFF2ECF9),
    brown: Color(0xFF2E1A47),
    bgPage: Color(0xFFF6F2FB),
    cardBg: Colors.white,
    textPrimary: Color(0xFF26153B),
    textSecondary: Color(0xFF66537D),
    lavender: Color(0xFFE8DDF7),
    purple: Color(0xFF6D3FA3),
    searchBorder: Color(0xFF976CC7),
    recCardBg: Color(0xFF3F2361),
    recIconBox: Color(0xFFD4B5F2),
    categoryCircle: Color(0xFFC299E8),
  );

  static const _ColorPalette _strawberryPalette = _ColorPalette(
    coral: Color(0xFFDE4B6B),
    coralDark: Color(0xFFB83552),
    amber: Color(0xFFE87A64),
    teal: Color(0xFF339989),
    cream: Color(0xFFFCECEF),
    brown: Color(0xFF4A1422),
    bgPage: Color(0xFFFFF3F5),
    cardBg: Colors.white,
    textPrimary: Color(0xFF3D101B),
    textSecondary: Color(0xFF7D4754),
    lavender: Color(0xFFFADAE2),
    purple: Color(0xFFC23B5C),
    searchBorder: Color(0xFFEB6884),
    recCardBg: Color(0xFF5E1B2C),
    recIconBox: Color(0xFFF7B2C2),
    categoryCircle: Color(0xFFF28DA3),
  );

  static const _ColorPalette _coklatPalette = _ColorPalette(
    coral: Color(0xFF7A4928),
    coralDark: Color(0xFF5C351B),
    amber: Color(0xFFA66B3E),
    teal: Color(0xFF4E7D68),
    cream: Color(0xFFF5ECE4),
    brown: Color(0xFF2E180B),
    bgPage: Color(0xFFF8F2EC),
    cardBg: Colors.white,
    textPrimary: Color(0xFF261308),
    textSecondary: Color(0xFF6B4F3E),
    lavender: Color(0xFFEDE0D4),
    purple: Color(0xFF663B1E),
    searchBorder: Color(0xFF945E38),
    recCardBg: Color(0xFF3B2010),
    recIconBox: Color(0xFFD9AE84),
    categoryCircle: Color(0xFFC79263),
  );

  static _ColorPalette get _current {
    switch (AppThemeController.currentTheme.value) {
      case AppThemeOption.matcha:
        return _matchaPalette;
      case AppThemeOption.taro:
        return _taroPalette;
      case AppThemeOption.strawberry:
        return _strawberryPalette;
      case AppThemeOption.coklat:
        return _coklatPalette;
      case AppThemeOption.defaultTheme:
        return _defaultPalette;
    }
  }

  static Color get coral => _current.coral;
  static Color get coralDark => _current.coralDark;
  static Color get amber => _current.amber;
  static Color get teal => _current.teal;
  static Color get cream => _current.cream;
  static Color get brown => _current.brown;

  static Color get bgPage => _current.bgPage;
  static Color get cardBg => _current.cardBg;
  static Color get textPrimary => _current.textPrimary;
  static Color get textSecondary => _current.textSecondary;

  static Color get lavender => _current.lavender;
  static Color get purple => _current.purple;
  static Color get searchBorder => _current.searchBorder;
  static Color get recCardBg => _current.recCardBg;
  static Color get recIconBox => _current.recIconBox;
  static Color get categoryCircle => _current.categoryCircle;
}