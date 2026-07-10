import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/models/file_item.dart';
import '../../widgets/browser/breadcrumb_bar.dart';
import '../../widgets/common/empty_state.dart';
import '../browser/browser_screen.dart';

class ImagesScreen extends ConsumerWidget {
  const ImagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(imagesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Images'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.home, color: Colors.red, size: 20),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 16, color: AppColors.textSecondary),
                const Icon(Icons.image, color: AppColors.iconImages, size: 20),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: foldersAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
              error: (e, _) => EmptyState(
                icon: Icons.image_outlined,
                title: 'Could not load images',
                errorMessage: '$e',
              ),
              data: (folders) => folders.isEmpty
                  ? const EmptyState(
                      icon: Icons.image_outlined,
                      title: 'No images found',
                    )
                  : _ImageGrid(folders: folders),
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders a real decoded thumbnail for a folder's most recent image,
/// downsampled with cacheWidth so it's cheap even on low-end devices.
class _ImageFolderThumb extends StatelessWidget {
  final String? path;
  const _ImageFolderThumb({required this.path});

  @override
  Widget build(BuildContext context) {
    if (path == null || path!.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: const Center(child: Icon(Icons.image, size: 36, color: Colors.grey)),
      );
    }
    return Image.file(
      File(path!),
      fit: BoxFit.cover,
      cacheWidth: 240,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey.shade200,
        child: const Center(child: Icon(Icons.broken_image, size: 32, color: Colors.grey)),
      ),
    );
  }
}

class _ImageGrid extends ConsumerWidget {
  final List<FileItem> folders;
  const _ImageGrid({required this.folders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.8,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: folders.length,
      itemBuilder: (_, i) {
        final folder = folders[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BrowserScreen(path: folder.path, title: folder.name),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: _ImageFolderThumb(path: folder.previewPath),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${folder.name} (${folder.itemCount})',
                style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
