import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class HistoryItem {
  final String path;
  final String name;
  final DateTime visitedAt;

  const HistoryItem({
    required this.path,
    required this.name,
    required this.visitedAt,
  });

  Map<String, dynamic> toJson() => {
    'path': path,
    'name': name,
    'visitedAt': visitedAt.millisecondsSinceEpoch,
  };

  factory HistoryItem.fromJson(Map<String, dynamic> j) => HistoryItem(
    path: j['path'] as String,
    name: j['name'] as String,
    visitedAt: DateTime.fromMillisecondsSinceEpoch(j['visitedAt'] as int),
  );
}

class HistoryNotifier extends StateNotifier<List<HistoryItem>> {
  HistoryNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.prefHistory);
    if (raw != null) {
      final list = (jsonDecode(raw) as List)
          .map((e) => HistoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
      state = list;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefHistory,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  void push(String path, String name) {
    final now = DateTime.now();
    state = [
      HistoryItem(path: path, name: name, visitedAt: now),
      ...state.where((h) => h.path != path).take(49),
    ];
    _save();
  }

  void clear() {
    state = [];
    _save();
  }
}

final historyProvider = StateNotifierProvider<HistoryNotifier, List<HistoryItem>>(
  (ref) => HistoryNotifier(),
);
