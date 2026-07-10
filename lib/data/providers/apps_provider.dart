import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';

// 1. Fixed Provider for Installed Apps (No positional parameters expected)
final installedAppsProvider = FutureProvider<List<AppInfo>>((ref) async {
  // 🌟 Sirf 'withIcon' named parameter pass karein
  List<AppInfo> apps = await InstalledApps.getInstalledApps(
    withIcon: true,
  );

  apps.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
  return apps;
});

// 2. Downloaded APKs Provider
final downloadedApksProvider = FutureProvider<List<File>>((ref) async {
  final List<File> apkFiles = [];
  try {
    final rootDir = Directory('/storage/emulated/0');
    if (await rootDir.exists()) {
      final List<FileSystemEntity> entities = rootDir.listSync(recursive: false, followLinks: false);

      for (var entity in entities) {
        if (entity.path.endsWith('/Android')) continue;

        if (entity is File && entity.path.endsWith('.apk')) {
          apkFiles.add(entity);
        } else if (entity is Directory) {
          try {
            final subEntities = entity.listSync(recursive: true, followLinks: false);
            for (var subEntity in subEntities) {
              if (subEntity is File && subEntity.path.endsWith('.apk')) {
                apkFiles.add(subEntity);
              }
            }
          } catch (_) {
            continue;
          }
        }
      }
    }
  } catch (e) {
    print("Error scanning APKs safeloop: $e");
  }
  return apkFiles;
});