
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState());

  static const String themeKey = 'theme_mode';
  static const String goalKey = 'annual_goal';

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString(themeKey);
    final savedGoal = prefs.getInt(goalKey);

    ThemeMode themeMode = ThemeMode.system;

    if (savedTheme == 'light') {
      themeMode = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      themeMode = ThemeMode.dark;
    }

    emit(SettingsState(
      themeMode: themeMode,
      annualGoal: savedGoal ?? 12,
    ));
  }

  Future<void> changeTheme(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(themeKey, themeMode.name);

    emit(state.copyWith(themeMode: themeMode));
  }

  Future<void> changeAnnualGoal(int goal) async {
    if (goal < 1 || goal > 365) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(goalKey, goal);

    emit(state.copyWith(annualGoal: goal));
  }
}
