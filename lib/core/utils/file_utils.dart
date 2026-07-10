import 'dart:io';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import '../constants/app_constants.dart';

class FileUtils {
  FileUtils._();

  // ─── Size formatting ────────────────────────────────────────────────────────
  static String formatBytes(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(i == 0 ? 0 : decimals)} ${suffixes[i]}';
  }

  static String formatBytesShort(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  // ─── Date formatting ────────────────────────────────────────────────────────
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String formatDateGroupKey(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return DateFormat('MMMM d, yyyy').format(date);
    }
    return DateFormat('MMMM d, yyyy').format(date);
  }

  // ─── Extension helpers ──────────────────────────────────────────────────────
  static String getExtension(String path) {
    return p.extension(path).replaceFirst('.', '').toLowerCase();
  }

  static bool isImage(String path) {
    return AppConstants.imageExtensions.contains(getExtension(path));
  }

  static bool isAudio(String path) {
    return AppConstants.audioExtensions.contains(getExtension(path));
  }

  static bool isVideo(String path) {
    return AppConstants.videoExtensions.contains(getExtension(path));
  }

  static bool isDocument(String path) {
    return AppConstants.documentExtensions.contains(getExtension(path));
  }

  static bool isArchive(String path) {
    return AppConstants.archiveExtensions.contains(getExtension(path));
  }

  static bool isApk(String path) {
    return AppConstants.apkExtensions.contains(getExtension(path));
  }

  static bool isHidden(FileSystemEntity entity) {
    return p.basename(entity.path).startsWith('.');
  }

  static String getMimeType(String path) {
    return lookupMimeType(path) ?? 'application/octet-stream';
  }

  // ─── Directory helpers ──────────────────────────────────────────────────────
  static Future<int> countItems(Directory dir) async {
    try {
      int count = 0;
      await for (final _ in dir.list()) {
        count++;
      }
      return count;
    } catch (_) {
      return 0;
    }
  }

  static Future<int> getDirSize(Directory dir) async {
    try {
      int total = 0;
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            total += await entity.length();
          } catch (_) {}
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  static Future<List<FileSystemEntity>> listDirectory(
    Directory dir, {
    bool showHidden = false,
    String sortBy = 'name',
    bool sortAsc = true,
  }) async {
    try {
      final entities = await dir.list().toList();
      final filtered = showHidden
          ? entities
          : entities.where((e) => !isHidden(e)).toList();

      filtered.sort((a, b) {
        // Directories first
        final aIsDir = a is Directory;
        final bIsDir = b is Directory;
        if (aIsDir && !bIsDir) return -1;
        if (!aIsDir && bIsDir) return 1;

        int cmp = 0;
        switch (sortBy) {
          case 'name':
            cmp = p.basename(a.path).toLowerCase().compareTo(
                  p.basename(b.path).toLowerCase(),
                );
            break;
          case 'date':
            final aStat = a.statSync();
            final bStat = b.statSync();
            cmp = aStat.modified.compareTo(bStat.modified);
            break;
          case 'size':
            if (a is File && b is File) {
              cmp = a.lengthSync().compareTo(b.lengthSync());
            }
            break;
          default:
            cmp = p.basename(a.path).toLowerCase().compareTo(
                  p.basename(b.path).toLowerCase(),
                );
        }
        return sortAsc ? cmp : -cmp;
      });
      return filtered;
    } catch (_) {
      return [];
    }
  }

  static String getItemCountLabel(int count) {
    return count == 1 ? '1 item' : '$count items';
  }
}
