import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class FavoriteItem {
  final String path;
  final String name;
  final bool isPinned;

  const FavoriteItem({
    required this.path,
    required this.name,
    this.isPinned = false,
  });

  Map<String, dynamic> toJson() => {'path': path, 'name': name, 'pinned': isPinned};
  factory FavoriteItem.fromJson(Map<String, dynamic> j) => FavoriteItem(
    path: j['path'] as String,
    name: j['name'] as String,
    isPinned: j['pinned'] as bool? ?? false,
  );
}

class FavoritesNotifier extends StateNotifier<List<FavoriteItem>> {
  FavoritesNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefFavorites);
    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .map((e) => FavoriteItem.fromJson(e as Map<String, dynamic>))
          .toList();
      state = list;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefFavorites,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  bool isFavorite(String path) => state.any((f) => f.path == path);

  void add(String path, String name) {
    if (!isFavorite(path)) {
      state = [...state, FavoriteItem(path: path, name: name)];
      _save();
    }
  }

  void remove(String path) {
    state = state.where((f) => f.path != path).toList();
    _save();
  }

  void togglePin(String path) {
    state = state.map((f) {
      if (f.path == path) {
        return FavoriteItem(path: f.path, name: f.name, isPinned: !f.isPinned);
      }
      return f;
    }).toList();
    _save();
  }

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = list;
    _save();
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<FavoriteItem>>(
  (ref) => FavoritesNotifier(),
);
