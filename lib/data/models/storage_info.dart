import '../../core/utils/file_utils.dart';

class StorageInfo {
  final int totalBytes;
  final int usedBytes;
  final int freeBytes;

  const StorageInfo({
    required this.totalBytes,
    required this.usedBytes,
    required this.freeBytes,
  });

  double get usedPercent => totalBytes > 0 ? usedBytes / totalBytes : 0;
  int get usedPercentInt => (usedPercent * 100).round();

  String get totalLabel => FileUtils.formatBytesShort(totalBytes);
  String get usedLabel => FileUtils.formatBytesShort(usedBytes);
  String get freeLabel => FileUtils.formatBytesShort(freeBytes);

  StorageInfo copyWith({int? totalBytes, int? usedBytes, int? freeBytes}) {
    return StorageInfo(
      totalBytes: totalBytes ?? this.totalBytes,
      usedBytes: usedBytes ?? this.usedBytes,
      freeBytes: freeBytes ?? this.freeBytes,
    );
  }
}

class StorageBreakdown {
  final int imagesBytes;
  final int audioBytes;
  final int videosBytes;
  final int documentsBytes;
  final int archivesBytes;
  final int othersBytes;

  const StorageBreakdown({
    required this.imagesBytes,
    required this.audioBytes,
    required this.videosBytes,
    required this.documentsBytes,
    required this.archivesBytes,
    required this.othersBytes,
  });

  String get imagesLabel => FileUtils.formatBytesShort(imagesBytes);
  String get audioLabel => FileUtils.formatBytesShort(audioBytes);
  String get videosLabel => FileUtils.formatBytesShort(videosBytes);
  String get documentsLabel => FileUtils.formatBytesShort(documentsBytes);
  String get archivesLabel => FileUtils.formatBytesShort(archivesBytes);
  String get othersLabel => FileUtils.formatBytesShort(othersBytes);
}

class LargeFile {
  final String path;
  final String name;
  final int size;

  const LargeFile({
    required this.path,
    required this.name,
    required this.size,
  });

  String get sizeLabel => FileUtils.formatBytesShort(size);
}

class DuplicateFile {
  final String name;
  final String path;
  final int size;

  const DuplicateFile({
    required this.name,
    required this.path,
    required this.size,
  });

  String get sizeLabel => FileUtils.formatBytesShort(size);
}
