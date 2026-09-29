import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/file_item.dart';
import '../models/storage_info.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/file_utils.dart';

// ─── Storage info ────────────────────────────────────────────────────────────
final storageInfoProvider = FutureProvider<StorageInfo>((ref) async {
  try {
    final dir = await getExternalStorageDirectory();
    if (dir == null) throw Exception('No external storage');

    // Use df command to get real storage info
    final result = await Process.run('df', ['-k', dir.path]);
    if (result.exitCode == 0) {
      final lines = (result.stdout as String).trim().split('\n');
      if (lines.length > 1) {
        final parts = lines[1].split(RegExp(r'\s+'));
        if (parts.length >= 4) {
          final total = int.tryParse(parts[1]) ?? 0;
          final used = int.tryParse(parts[2]) ?? 0;
          final free = int.tryParse(parts[3]) ?? 0;
          return StorageInfo(
            totalBytes: total * 1024,
            usedBytes: used * 1024,
            freeBytes: free * 1024,
          );
        }
      }
    }
  } catch (_) {}
  // Fallback: mock values
  const total = 128 * 1024 * 1024 * 1024;
  final used = (total * 0.87).toInt();
  return StorageInfo(
      totalBytes: total, usedBytes: used, freeBytes: total - used);
});

class BrowserState {
  final String currentPath;
  final List<String> breadcrumbs;
  final List<FileItem> items;
  final bool loading;
  final String? error;

  const BrowserState({
    required this.currentPath,
    required this.breadcrumbs,
    required this.items,
    this.loading = false,
    this.error,
  });

  BrowserState copyWith({
    String? currentPath,
    List<String>? breadcrumbs,
    List<FileItem>? items,
    bool? loading,
    String? error,
  }) {
    return BrowserState(
      currentPath: currentPath ?? this.currentPath,
      breadcrumbs: breadcrumbs ?? this.breadcrumbs,
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class BrowserNotifier extends StateNotifier<BrowserState> {
  BrowserNotifier(String initialPath)
      : super(BrowserState(
          currentPath: initialPath,
          breadcrumbs: [initialPath],
          items: [],
          loading: true,
        )) {
    _loadDirectory(initialPath);
  }

  Future<void> _loadDirectory(String path) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final dir = Directory(path);
      if (!await dir.exists()) {
        state =
            state.copyWith(loading: false, error: 'Directory does not exist');
        return;
      }

      final entities = await FileUtils.listDirectory(dir, showHidden: false);
      final items = <FileItem>[];
      for (final entity in entities) {
        int count = 0;
        if (entity is Directory) {
          count = await FileUtils.countItems(entity);
        }
        items.add(FileItem.fromEntity(entity, itemCount: count));
      }
      state = state.copyWith(items: items, loading: false);
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: 'Cannot access this directory: $e',
      );
    }
  }

  Future<void> navigate(String path) async {
    final crumbs = List<String>.from(state.breadcrumbs);
    if (!crumbs.contains(path)) crumbs.add(path);
    state = state.copyWith(currentPath: path, breadcrumbs: crumbs);
    await _loadDirectory(path);
  }

// Naya Provider: Flat list for direct grid view
  final flatImagesProvider = FutureProvider<List<File>>((ref) async {
    final List<File> allImages = [];
    final exts =
        AppConstants.imageExtensions.map((e) => e.toLowerCase()).toList();

    try {
      final rootDir = Directory('/storage/emulated/0');
      if (!await rootDir.exists()) return [];

      // Recursive search
      await for (final entity in rootDir
          .list(recursive: true, followLinks: false)
          .handleError((_) {})) {
        if (entity is File) {
          final path = entity.path;
          // System folder skip karein
          if (path.contains('/Android/data') ||
              path.contains('/Android/obb') ||
              path.contains('/.')) {
            continue;
          }
          final ext = FileUtils.getExtension(path).toLowerCase();
          if (exts.contains(ext)) {
            allImages.add(entity);
          }
        }
      }
    } catch (_) {}

    // Nayi photos pehle dikhane ke liye sort karein
    allImages
        .sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return allImages;
  });
  Future<bool> goBack() async {
    final crumbs = List<String>.from(state.breadcrumbs);
    if (crumbs.length <= 1) return false;
    crumbs.removeLast();
    final prev = crumbs.last;
    state = state.copyWith(currentPath: prev, breadcrumbs: crumbs);
    await _loadDirectory(prev);
    return true;
  }

  Future<void> refresh() => _loadDirectory(state.currentPath);

  Future<void> createFolder(String name) async {
    final dir = Directory('${state.currentPath}/$name');
    await dir.create();
    refresh();
  }

  Future<void> deleteItem(FileItem item) async {
    if (item.isDirectory) {
      await Directory(item.path).delete(recursive: true);
    } else {
      await File(item.path).delete();
    }
    refresh();
  }

  Future<void> renameItem(FileItem item, String newName) async {
    final parent = Directory(item.path).parent.path;
    if (item.isDirectory) {
      await Directory(item.path).rename('$parent/$newName');
    } else {
      await File(item.path).rename('$parent/$newName');
    }
    refresh();
  }
}

final browserProvider =
    StateNotifierProvider.family<BrowserNotifier, BrowserState, String>(
  (ref, path) => BrowserNotifier(path),
);

class StoragePermissionNotifier extends StateNotifier<AsyncValue<bool>> {
  StoragePermissionNotifier() : super(const AsyncValue.loading()) {
    checkOnly();
  }

  Future<int> _sdkInt() async {
    if (!Platform.isAndroid) return 0;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.version.sdkInt;
    } catch (_) {
      return 0;
    }
  }

  Future<void> checkOnly() async {
    if (!Platform.isAndroid) {
      state = const AsyncValue.data(true);
      return;
    }
    try {
      final sdk = await _sdkInt();
      bool granted;
      if (sdk >= 30) {
        granted = await Permission.manageExternalStorage.status.isGranted;
      } else if (sdk >= 23) {
        granted = await Permission.storage.status.isGranted;
      } else {
        granted = true;
      }
      state = AsyncValue.data(granted);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> request() async {
    if (!Platform.isAndroid) {
      state = const AsyncValue.data(true);
      return true;
    }
    try {
      final sdk = await _sdkInt();
      bool granted;
      if (sdk >= 30) {
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          status = await Permission.manageExternalStorage.request();
        }
        granted = status.isGranted;
        if (sdk >= 33) {
          await [Permission.photos, Permission.videos, Permission.audio]
              .request();
        }
      } else if (sdk >= 23) {
        final status = await Permission.storage.request();
        granted = status.isGranted;
      } else {
        granted = true;
      }
      state = AsyncValue.data(granted);
      return granted;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> isPermanentlyDenied() async {
    if (!Platform.isAndroid) return false;
    final sdk = await _sdkInt();
    if (sdk >= 30) {
      return Permission.manageExternalStorage.status.isPermanentlyDenied;
    }
    if (sdk >= 23) {
      return Permission.storage.status.isPermanentlyDenied;
    }
    return false;
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}

final storagePermissionProvider =
    StateNotifierProvider<StoragePermissionNotifier, AsyncValue<bool>>(
  (ref) => StoragePermissionNotifier(),
);

final externalStoragePathProvider = FutureProvider<String?>((ref) async {
  try {
    if (Platform.isAndroid) {
      const path = '/storage/emulated/0';
      if (await Directory(path).exists()) return path;
    }
    final dir = await getExternalStorageDirectory();
    var d = dir;
    while (d != null) {
      final parent = Directory(d.path).parent;
      if (parent.path == d.path) break;
      d = parent;
    }
    return d?.path;
  } catch (_) {
    return null;
  }
});

// ─── Media categories providers ──────────────────────────────────────────────
final imagesProvider = FutureProvider<List<FileItem>>((ref) async {
  return _findByCategory('/storage/emulated/0', AppConstants.imageExtensions);
});

final audioProvider = FutureProvider<List<FileItem>>((ref) async {
  return _findByCategory('/storage/emulated/0', AppConstants.audioExtensions);
});

final videosProvider = FutureProvider<List<FileItem>>((ref) async {
  return _findByCategory('/storage/emulated/0', AppConstants.videoExtensions);
});

final documentsProvider = FutureProvider<List<FileItem>>((ref) async {
  return _findByCategory(
      '/storage/emulated/0', AppConstants.documentExtensions);
});

final appsProvider = FutureProvider<List<FileItem>>((ref) async {
  return _findByCategory('/storage/emulated/0', AppConstants.apkExtensions);
});

final newFilesProvider = FutureProvider<List<FileItem>>((ref) async {
  final cutoff =
      DateTime.now().subtract(const Duration(days: AppConstants.newFilesDays));
  final files = <FileItem>[];
  try {
    final rootDir = Directory('/storage/emulated/0');
    if (await rootDir.exists()) {
      await for (final entity
          in rootDir.list(recursive: true, followLinks: false).handleError((_) {
        // Restricted system folders ke individual files block exceptions ko skip karne ke liye
      })) {
        if (entity is File) {
          final path = entity.path;
          if (path.contains('/Android/data') ||
              path.contains('/Android/obb') ||
              path.startsWith('.')) {
            continue;
          }
          final stat = entity.statSync();
          if (stat.modified.isAfter(cutoff)) {
            files.add(FileItem.fromEntity(entity));
          }
        }
      }
    }
  } catch (_) {}
  files.sort((a, b) => b.modified.compareTo(a.modified));
  return files;
});

Future<List<FileItem>> _findByCategory(String root, List<String> exts) async {
  final folders = <String, List<FileItem>>{};
  final lowerExts = exts.map((e) => e.toLowerCase()).toList();

  try {
    final rootDir = Directory(root);
    if (!await rootDir.exists()) return [];

    await for (final entity in rootDir
        .list(recursive: true, followLinks: false)
        .handleError((error) {})) {
      if (entity is File) {
        final path = entity.path;

        if (path.contains('/Android/data') ||
            path.contains('/Android/obb') ||
            path.contains('/.')) {
          continue;
        }

        final ext = FileUtils.getExtension(path).toLowerCase();
        if (lowerExts.contains(ext)) {
          final parent = Directory(path).parent.path;
          folders.putIfAbsent(parent, () => []);
          folders[parent]!.add(FileItem.fromEntity(entity));
        }
      }
    }
  } catch (_) {}

  if (folders.isEmpty) return [];

  return folders.entries.map((e) {
    final dir = Directory(e.key);
    final sorted = List<FileItem>.from(e.value)
      ..sort((a, b) => b.modified.compareTo(a.modified));

    String folderName = 'Unknown Folder';
    if (dir.uri.pathSegments.where((s) => s.isNotEmpty).isNotEmpty) {
      folderName = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
    }

    return FileItem(
      path: e.key,
      name: folderName,
      isDirectory: true,
      size: 0,
      modified: sorted.first.modified,
      type: FileItemType.directory,
      itemCount: e.value.length,
      previewPath: sorted.first.path,
    );
  }).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
}

class FolderStats {
  final int fileCount;
  final int totalBytes;
  const FolderStats({required this.fileCount, required this.totalBytes});
}

final downloadsStatsProvider = FutureProvider<FolderStats>((ref) async {
  try {
    final dir = Directory('/storage/emulated/0/Download');
    if (!await dir.exists()) {
      return const FolderStats(fileCount: 0, totalBytes: 0);
    }
    int count = 0;
    int bytes = 0;
    await for (final entity
        in dir.list(recursive: true, followLinks: false).handleError((_) {})) {
      if (entity is File) {
        count++;
        try {
          bytes += await entity.length();
        } catch (_) {}
      }
    }
    return FolderStats(fileCount: count, totalBytes: bytes);
  } catch (_) {
    return const FolderStats(fileCount: 0, totalBytes: 0);
  }
});
