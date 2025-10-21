import 'package:flutter_riverpod/legacy.dart';
import 'package:riverpod/riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends StateNotifier<bool> {
  ThemeNotifier() : super(false);

  Future<void> getTheme() async {
    var prefs = await SharedPreferences.getInstance();
    bool? isDark = prefs.getBool('isDarkTheme');
    if (isDark != null) {
      state = isDark;
    }
  }

  Future<void> changeTheme(bool isDark) async {
    var prefs = await SharedPreferences.getInstance();
    if (isDark) {
      prefs.setBool('isDarkTheme', true);
    } else {
      prefs.setBool('isDarkTheme', false);
    }
    state = isDark;
  }
}

final ThemeController = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  final notifier = ThemeNotifier();
  notifier.getTheme();
  return notifier;
});