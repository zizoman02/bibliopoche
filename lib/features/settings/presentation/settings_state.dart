
import 'package:flutter/material.dart';

class SettingsState {
  final ThemeMode themeMode;
  final int annualGoal;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.annualGoal = 12,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    int? annualGoal,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      annualGoal: annualGoal ?? this.annualGoal,
    );
  }
}
