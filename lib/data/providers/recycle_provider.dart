import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class RecycledFavorite {
  final String path;
  final String name;
  final DateTime removedAt;

  const RecycledFavorite({
    required this.path,
    required this.name,
    required this.removedAt,
  });

  Map<String, dynamic> toJson() => {
    'path': path,
    'name': name,
    'removedAt': removedAt.toIso8601String(),
  };

  factory RecycledFavorite.fromJson(Map<String, dynamic> j) => RecycledFavorite(
    path: j['path'] as String,
    name: j['name'] as String,
    removedAt: DateTime.tryParse(j['removedAt'] as String? ?? '') ?? DateTime.now(),
  );
}

class RecycleBinNotifier extends StateNotifier<List<RecycledFavorite>> {
  RecycleBinNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefRecycleBin);
    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .map((e) => RecycledFavorite.fromJson(e as Map<String, dynamic>))
          .toList();
      state = list;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefRecycleBin,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  /// Moves a removed favorite into the recycle bin.
  void add(String path, String name) {
    // Avoid duplicate entries for the same path.
    final withoutDupe = state.where((r) => r.path != path).toList();
    state = [
      RecycledFavorite(path: path, name: name, removedAt: DateTime.now()),
      ...withoutDupe,
    ];
    _save();
  }

  /// Removes an entry from the bin (used when restoring, or deleting forever)
  /// and returns it so the caller can decide what to do with it.
  RecycledFavorite? takeOut(String path) {
    RecycledFavorite? found;
    for (final r in state) {
      if (r.path == path) {
        found = r;
        break;
      }
    }
    if (found != null) {
      state = state.where((r) => r.path != path).toList();
      _save();
    }
    return found;
  }

  void clearAll() {
    state = [];
    _save();
  }
}

final recycleBinProvider =
StateNotifierProvider<RecycleBinNotifier, List<RecycledFavorite>>(
      (ref) => RecycleBinNotifier(),
);