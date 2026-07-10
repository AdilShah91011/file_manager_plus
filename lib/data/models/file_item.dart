import 'dart:io';
import 'package:path/path.dart' as p;
import '../../core/utils/file_utils.dart';

enum FileItemType { directory, image, audio, video, document, archive, apk, other }

class FileItem {
  final String path;
  final String name;
  final bool isDirectory;
  final int size;
  final DateTime modified;
  final FileItemType type;
  final int itemCount; // for directories
  final String? previewPath; // sample file path used for folder thumbnails

  const FileItem({
    required this.path,
    required this.name,
    required this.isDirectory,
    required this.size,
    required this.modified,
    required this.type,
    this.itemCount = 0,
    this.previewPath,
  });

  factory FileItem.fromEntity(FileSystemEntity entity, {int itemCount = 0}) {
    final stat = entity.statSync();
    final name = p.basename(entity.path);
    final isDir = entity is Directory;
    FileItemType type = FileItemType.other;
    if (isDir) {
      type = FileItemType.directory;
    } else if (FileUtils.isImage(entity.path)) {
      type = FileItemType.image;
    } else if (FileUtils.isAudio(entity.path)) {
      type = FileItemType.audio;
    } else if (FileUtils.isVideo(entity.path)) {
      type = FileItemType.video;
    } else if (FileUtils.isDocument(entity.path)) {
      type = FileItemType.document;
    } else if (FileUtils.isArchive(entity.path)) {
      type = FileItemType.archive;
    } else if (FileUtils.isApk(entity.path)) {
      type = FileItemType.apk;
    }
    return FileItem(
      path: entity.path,
      name: name,
      isDirectory: isDir,
      size: isDir ? 0 : stat.size,
      modified: stat.modified,
      type: type,
      itemCount: itemCount,
    );
  }

  String get extension => FileUtils.getExtension(path);
  String get sizeLabel => isDirectory
      ? FileUtils.getItemCountLabel(itemCount)
      : FileUtils.formatBytes(size);
  String get dateLabel => FileUtils.formatDateShort(modified);
}
