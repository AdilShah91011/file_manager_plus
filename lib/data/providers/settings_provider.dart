import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class AppSettings {
  final String viewMode;
  final String sortBy;
  final bool sortAsc;
  final bool showHidden;
  final bool useRecycleBin;
  final bool showHistory;
  final bool showBinConfirmation;
  final bool detectUsb;
  final bool showSystemStorage;
  final bool showDualStorage;
  final String dateFormat;
  final String fileSizeUnit;
  final String musicPlayerEngine;

  const AppSettings({
    this.viewMode = AppConstants.viewList,
    this.sortBy = AppConstants.sortName,
    this.sortAsc = true,
    this.showHidden = false,
    this.useRecycleBin = true,
    this.showHistory = true,
    this.showBinConfirmation = true,
    this.detectUsb = true,
    this.showSystemStorage = false,
    this.showDualStorage = false,
    this.dateFormat = 'MMM d, yyyy',
    this.fileSizeUnit = 'GB',
    this.musicPlayerEngine = 'Built-in player',
  });

  AppSettings copyWith({
    String? viewMode,
    String? sortBy,
    bool? sortAsc,
    bool? showHidden,
    bool? useRecycleBin,
    bool? showHistory,
    bool? showBinConfirmation,
    bool? detectUsb,
    bool? showSystemStorage,
    bool? showDualStorage,
    String? dateFormat,
    String? fileSizeUnit,
    String? musicPlayerEngine,
  }) {
    return AppSettings(
      viewMode: viewMode ?? this.viewMode,
      sortBy: sortBy ?? this.sortBy,
      sortAsc: sortAsc ?? this.sortAsc,
      showHidden: showHidden ?? this.showHidden,
      useRecycleBin: useRecycleBin ?? this.useRecycleBin,
      showHistory: showHistory ?? this.showHistory,
      showBinConfirmation: showBinConfirmation ?? this.showBinConfirmation,
      detectUsb: detectUsb ?? this.detectUsb,
      showSystemStorage: showSystemStorage ?? this.showSystemStorage,
      showDualStorage: showDualStorage ?? this.showDualStorage,
      dateFormat: dateFormat ?? this.dateFormat,
      fileSizeUnit: fileSizeUnit ?? this.fileSizeUnit,
      musicPlayerEngine: musicPlayerEngine ?? this.musicPlayerEngine,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppSettings(
      viewMode: prefs.getString(AppConstants.prefViewMode) ?? AppConstants.viewList,
      sortBy: prefs.getString(AppConstants.prefSortBy) ?? AppConstants.sortName,
      sortAsc: prefs.getBool(AppConstants.prefSortAsc) ?? true,
      showHidden: prefs.getBool(AppConstants.prefShowHidden) ?? false,
      useRecycleBin: prefs.getBool(AppConstants.prefUseBin) ?? true,
      showHistory: prefs.getBool(AppConstants.prefShowHistory) ?? true,
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefViewMode, state.viewMode);
    await prefs.setString(AppConstants.prefSortBy, state.sortBy);
    await prefs.setBool(AppConstants.prefSortAsc, state.sortAsc);
    await prefs.setBool(AppConstants.prefShowHidden, state.showHidden);
    await prefs.setBool(AppConstants.prefUseBin, state.useRecycleBin);
    await prefs.setBool(AppConstants.prefShowHistory, state.showHistory);
  }

  void setViewMode(String mode) {
    state = state.copyWith(viewMode: mode);
    _save();
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
    _save();
  }

  void toggleSortOrder() {
    state = state.copyWith(sortAsc: !state.sortAsc);
    _save();
  }

  void toggleShowHidden() {
    state = state.copyWith(showHidden: !state.showHidden);
    _save();
  }

  void toggleUseRecycleBin() {
    state = state.copyWith(useRecycleBin: !state.useRecycleBin);
    _save();
  }

  void toggleShowHistory() {
    state = state.copyWith(showHistory: !state.showHistory);
    _save();
  }

  void toggleBinConfirmation() {
    state = state.copyWith(showBinConfirmation: !state.showBinConfirmation);
    _save();
  }

  void toggleDetectUsb() {
    state = state.copyWith(detectUsb: !state.detectUsb);
    _save();
  }

  void toggleSystemStorage() {
    state = state.copyWith(showSystemStorage: !state.showSystemStorage);
    _save();
  }

  void toggleDualStorage() {
    state = state.copyWith(showDualStorage: !state.showDualStorage);
    _save();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);
