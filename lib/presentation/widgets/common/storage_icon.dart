import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/file_item.dart';

class FileTypeIcon extends StatelessWidget {
  final FileItem item;
  final double size;

  const FileTypeIcon({super.key, required this.item, this.size = 40});

  @override
  Widget build(BuildContext context) {
    if (item.isDirectory) {
      return _FolderIcon(size: size);
    }
    return _fileIcon(item.type, size);
  }

  Widget _fileIcon(FileItemType type, double size) {
    switch (type) {
      case FileItemType.image:
        return _IconBox(
          icon: Icons.image,
          color: AppColors.iconImages,
          size: size,
        );
      case FileItemType.audio:
        return _IconBox(
          icon: Icons.music_note,
          color: AppColors.iconAudio,
          size: size,
        );
      case FileItemType.video:
        return _IconBox(
          icon: Icons.videocam,
          color: AppColors.iconVideos,
          size: size,
        );
      case FileItemType.document:
        return _IconBox(
          icon: Icons.description,
          color: AppColors.iconDocuments,
          size: size,
        );
      case FileItemType.archive:
        return _IconBox(
          icon: Icons.folder_zip,
          color: Colors.brown,
          size: size,
        );
      case FileItemType.apk:
        return _IconBox(
          icon: Icons.android,
          color: AppColors.iconApps,
          size: size,
        );
      default:
        return _IconBox(
          icon: Icons.insert_drive_file,
          color: AppColors.textSecondary,
          size: size,
        );
    }
  }
}

class _FolderIcon extends StatelessWidget {
  final double size;
  const _FolderIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.folder,
      color: AppColors.folderAmber,
      size: size,
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _IconBox({required this.icon, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(icon, color: color, size: size);
  }
}

/// Rounded square icon container used in home screen category cards
class CategoryIconWidget extends StatelessWidget {
  final Widget child;
  final double size;

  const CategoryIconWidget({super.key, required this.child, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Center(child: child),
    );
  }
}
