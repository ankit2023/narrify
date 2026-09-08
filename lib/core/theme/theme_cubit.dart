import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../services/storage_service.dart';

class ThemeState extends Equatable {
  final ThemeMode themeMode;
  final Color primaryColor;

  const ThemeState({required this.themeMode, required this.primaryColor});

  ThemeState copyWith({ThemeMode? themeMode, Color? primaryColor}) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      primaryColor: primaryColor ?? this.primaryColor,
    );
  }

  @override
  List<Object?> get props => [themeMode, primaryColor];
}

class ThemeCubit extends Cubit<ThemeState> {
  final StorageService _storageService;

  ThemeCubit(this._storageService)
    : super(
        ThemeState(
          themeMode: _storageService.getThemeMode(),
          primaryColor: _storageService.getPrimaryColor(),
        ),
      );

  Future<void> updateTheme(ThemeMode mode) async {
    await _storageService.saveThemeMode(mode);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> updateColor(Color color) async {
    await _storageService.savePrimaryColor(color);
    emit(state.copyWith(primaryColor: color));
  }
}
