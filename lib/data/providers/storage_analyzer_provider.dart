import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/file_utils.dart'; // Ensure formatBytes structure exist

// Category breakdown model holding dynamic sizes
class StorageBreakdown {
  final double totalSpaceGB;
  final double freeSpaceGB;
  final double usedSpaceGB;
  final double imagesSizeGB;
  final double videoSizeGB;
  final double audioSizeGB;
  final double docSizeGB;
  final double archiveSizeGB;
  final double othersSizeGB;
  final double largeFilesTotalGB;
  final double duplicateTotalMB;
  final List<File> largeFiles;
  final List<File> duplicateDownloads;

  StorageBreakdown({
    this.totalSpaceGB = 0.0,
    this.freeSpaceGB = 0.0,
    this.usedSpaceGB = 0.0,
    this.imagesSizeGB = 0.0,
    this.videoSizeGB = 0.0,
    this.audioSizeGB = 0.0,
    this.docSizeGB = 0.0,
    this.archiveSizeGB = 0.0,
    this.othersSizeGB = 0.0,
    this.largeFilesTotalGB = 0.0,
    this.duplicateTotalMB = 0.0,
    this.largeFiles = const [],
    this.duplicateDownloads = const [],
  });
}

// 🌟 Real Async Real-time Engine Provider
final realStorageAnalysisProvider = FutureProvider<StorageBreakdown>((ref) async {
  // Trackers counters inside loop byte sizes
  int imgBytes = 0, vidBytes = 0, audBytes = 0, docBytes = 0, zipBytes = 0, otherBytes = 0;
  List<File> largeFilesFound = [];
  Map<String, List<File>> nameMap = {};
  List<File> duplicatesFound = [];

  try {
    final rootDir = Directory('/storage/emulated/0');
    if (await rootDir.exists()) {
      // 🌟 Step 1: Pehle root directories uthayein bina recursive ke
      final List<FileSystemEntity> topLevelEntities = rootDir.listSync(recursive: false);

      for (var topEntity in topLevelEntities) {
        final topPath = topEntity.path.toLowerCase();

        // 🌟 Pure 'Android/data' ya 'Android/obb' system structural restrictions ko direct drop karein
        if (topPath.endsWith('/android')) continue;

        // Step 2: Baqi safe folders ke andar deep recursive file mapping chalaein
        if (topEntity is Directory) {
          try {
            final List<FileSystemEntity> subEntities = topEntity.listSync(recursive: true, followLinks: false);

            for (var entity in subEntities) {
              if (entity is File) {
                final path = entity.path.toLowerCase();
                int size = 0;
                try {
                  size = entity.lengthSync();
                } catch (_) {
                  continue; // Agar koi specific file system lock ho toh skip karein
                }

                // ─── Classification Engines ───
                if (path.endsWith('.jpg') || path.endsWith('.jpeg') || path.endsWith('.png') || path.endsWith('.webp') || path.endsWith('.gif')) {
                  imgBytes += size;
                } else if (path.endsWith('.mp4') || path.endsWith('.mkv') || path.endsWith('.avi') || path.endsWith('.3gp') || path.endsWith('.mov')) {
                  vidBytes += size;
                } else if (path.endsWith('.mp3') || path.endsWith('.wav') || path.endsWith('.m4a') || path.endsWith('.aac') || path.endsWith('.ogg')) {
                  audBytes += size;
                } else if (path.endsWith('.pdf') || path.endsWith('.doc') || path.endsWith('.docx') || path.endsWith('.txt') || path.endsWith('.xlsx')) {
                  docBytes += size;
                } else if (path.endsWith('.zip') || path.endsWith('.rar') || path.endsWith('.tar') || path.endsWith('.gz') || path.endsWith('.7z')) {
                  zipBytes += size;
                } else {
                  otherBytes += size;
                }

                // Large Files (> 10 MB)
                if (size > (10 * 1024 * 1024)) {
                  largeFilesFound.add(entity);
                }

                // Duplicate checking setup
                final name = entity.path.split('/').last;
                if (path.contains('/download/')) {
                  if (nameMap.containsKey(name)) {
                    nameMap[name]!.add(entity);
                  } else {
                    // nameMap[name] = [list: entity];
                    nameMap[name] = [entity];
                  }
                }
              }
            }
          } catch (e) {
            print("Sub-directory scan bypass for ${topEntity.path}: $e");
          }
        }
        // Agar main root par koi file pari ho
        else if (topEntity is File) {
          // Normal file calculation logic handles here...
          int size = topEntity.lengthSync();
          otherBytes += size;
        }
      }
    }
  } catch (e) {
    print("Storage analysis main loop error bypass: $e");
  }

  nameMap.forEach((key, list) {
    if (list.length > 1) {
      duplicatesFound.addAll(list.sublist(1));
    }
  });

  largeFilesFound.sort((a, b) => b.lengthSync().compareTo(a.lengthSync()));
  int totalLargeBytes = largeFilesFound.fold(0, (sum, item) => sum + item.lengthSync());
  int totalDuplicateBytes = duplicatesFound.fold(0, (sum, item) => sum + item.lengthSync());

  // 🌟 Calculate exact values dynamically based on items scan sum
  int scannedTotalBytes = imgBytes + vidBytes + audBytes + docBytes + zipBytes + otherBytes;
  double scannedUsedGB = scannedTotalBytes / (1024 * 1024 * 1024);

  // Total phone standard specs simulation bypass (e.g. 64GB or 128GB standard layouts)
  double totalDeviceSpaceGB = 64.0;
  double freeDeviceSpaceGB = (totalDeviceSpaceGB - scannedUsedGB).coerceAtLeast(4.5);
  return StorageBreakdown(
    totalSpaceGB: totalDeviceSpaceGB,
    freeSpaceGB: freeDeviceSpaceGB,
    usedSpaceGB: scannedUsedGB,
    imagesSizeGB: imgBytes / (1024 * 1024 * 1024),
    videoSizeGB: vidBytes / (1024 * 1024 * 1024),
    audioSizeGB: audBytes / (1024 * 1024 * 1024),
    docSizeGB: docBytes / (1024 * 1024 * 1024), // 🌟 MB se GB mein transform taaki calculation match ho
    archiveSizeGB: zipBytes / (1024 * 1024 * 1024),
    othersSizeGB: otherBytes / (1024 * 1024 * 1024),
    largeFilesTotalGB: totalLargeBytes / (1024 * 1024 * 1024),
    duplicateTotalMB: totalDuplicateBytes / (1024 * 1024),
    largeFiles: largeFilesFound,
    duplicateDownloads: duplicatesFound,
  );
});

// Extension helper to prevent negative values on calculations
extension on double {
  double coerceAtLeast(double minimumValue) => this < minimumValue ? minimumValue : this;
}