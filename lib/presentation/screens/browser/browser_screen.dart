import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/providers/favorites_provider.dart';
import '../../../data/providers/history_provider.dart';
import '../../../data/providers/settings_provider.dart';
import '../../../data/models/file_item.dart';
import '../../widgets/browser/breadcrumb_bar.dart';
import '../../widgets/browser/file_list_tile.dart';
import '../audio/audio_player_screen.dart';
import '../images/image_viewer_screen.dart';
import 'filter_sort_sheet.dart';

class BrowserScreen extends ConsumerWidget {
  final String path;
  final String title;

  const BrowserScreen({super.key, required this.path, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final browserState = ref.watch(browserProvider(path));
    final settings = ref.watch(settingsProvider);
    final storageAsync = ref.watch(storageInfoProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: BackButton(onPressed: () {
          final didPop = ref.read(browserProvider(path).notifier).goBack();
          didPop.then((went) {
            if (!went) Navigator.pop(context);
          });
        }),
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => _showFilterSheet(context, ref, settings),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => _handleMenu(v, context, ref),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'new', child: Text('+ New')),
              PopupMenuItem(value: 'analyze', child: Text('Analyze')),
              PopupMenuItem(value: 'refresh', child: Text('Refresh')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Breadcrumb + storage chip
          Container(
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: BreadcrumbBar(
                    paths: browserState.breadcrumbs,
                    rootPath: '/storage/emulated/0',
                    onTap: (p) => ref.read(browserProvider(path).notifier).navigate(p),
                  ),
                ),
                storageAsync.when(
                  data: (info) => _StorageChip(pct: info.usedPercentInt),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const Divider(height: 1),
          // File list
          Expanded(child: _FileList(path: path, settings: settings)),
        ],
      ),
    );
  }

  void _showSearch(BuildContext context, WidgetRef ref) {}

  void _showFilterSheet(BuildContext context, WidgetRef ref, AppSettings settings) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterSortSheet(
        currentViewMode: settings.viewMode,
        currentSortBy: settings.sortBy,
        sortAsc: settings.sortAsc,
        showHidden: settings.showHidden,
        onViewMode: (m) => ref.read(settingsProvider.notifier).setViewMode(m),
        onSortBy: (s) => ref.read(settingsProvider.notifier).setSortBy(s),
        onToggleSortOrder: () => ref.read(settingsProvider.notifier).toggleSortOrder(),
        onToggleHidden: () => ref.read(settingsProvider.notifier).toggleShowHidden(),
      ),
    );
  }

  void _handleMenu(String val, BuildContext context, WidgetRef ref) {
    switch (val) {
      case 'new':
        _showCreateFolderDialog(context, ref);
        break;
      case 'refresh':
        ref.read(browserProvider(path).notifier).refresh();
        break;
    }
  }

  void _showCreateFolderDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Folder'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Folder name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                ref.read(browserProvider(path).notifier).createFolder(ctrl.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('CREATE'),
          ),
        ],
      ),
    );
  }
}

class _FileList extends ConsumerWidget {
  final String path;
  final AppSettings settings;

  const _FileList({required this.path, required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(browserProvider(path));

    if (state.loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accent));
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(state.error!, textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return const Center(
        child: Text('Empty folder', style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    if (settings.viewMode == AppConstants.viewGrid) {
      return GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.8,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: state.items.length,
        itemBuilder: (_, i) => FileGridTile(
          item: state.items[i],
          onTap: () => _onItemTap(context, ref, state.items, i),
        ),
      );
    }

    return ListView.separated(
      itemCount: state.items.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
      itemBuilder: (_, i) {
        final item = state.items[i];
        return FileListTile(
          item: item,
          onTap: () => _onItemTap(context, ref, state.items, i),
          onLongPress: () => _showItemMenu(context, ref, item),
        );
      },
    );
  }

  void _onItemTap(
      BuildContext context, WidgetRef ref, List<FileItem> siblings, int index) async {
    final item = siblings[index];

    if (item.isDirectory) {
      // 📂 Directory navigation
      ref.read(historyProvider.notifier).push(item.path, item.name);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BrowserScreen(path: item.path, title: item.name),
        ),
      );
      return;
    }

    if (item.type == FileItemType.image) {
      // 🖼️ Open images in our own in-app viewer, not a third-party gallery app
      final images = siblings.where((f) => f.type == FileItemType.image).toList();
      final startIndex = images.indexWhere((f) => f.path == item.path);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ImageViewerScreen(
            items: images,
            initialIndex: startIndex < 0 ? 0 : startIndex,
          ),
        ),
      );
      return;
    }

    if (item.type == FileItemType.audio) {
      // 🎵 Play audio in our own in-app player, not a third-party music app
      final tracks = siblings.where((f) => f.type == FileItemType.audio).toList();
      final startIndex = tracks.indexWhere((f) => f.path == item.path);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AudioPlayerScreen(
            items: tracks,
            initialIndex: startIndex < 0 ? 0 : startIndex,
          ),
        ),
      );
      return;
    }

    // 📄 Everything else (documents, video, archives, apk, etc.) still opens
    // via the system/third-party handler as before.
    try {
      final result = await OpenFile.open(item.path);

      // Lowercase 'done' used here
      if (result.type != ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open file: ${result.message}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error playing/opening file: $e')),
      );
    }
  }
  void _showItemMenu(BuildContext context, WidgetRef ref, FileItem item) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _ItemActionSheet(item: item, ref: ref),
    );
  }
}

class _ItemActionSheet extends StatelessWidget {
  final FileItem item;
  final WidgetRef ref;

  const _ItemActionSheet({required this.item, required this.ref});

  @override
  Widget build(BuildContext context) {
    final isFav = ref.read(favoritesProvider.notifier).isFavorite(item.path);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(isFav ? Icons.star : Icons.star_border, color: AppColors.premium),
            title: Text(isFav ? 'Remove from favorites' : 'Add to favorites'),
            onTap: () {
              if (isFav) {
                ref.read(favoritesProvider.notifier).remove(item.path);
              } else {
                ref.read(favoritesProvider.notifier).add(item.path, item.name);
              }
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.drive_file_rename_outline),
            title: const Text('Rename'),
            onTap: () {
              Navigator.pop(context);
              _showRenameDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text('Copy'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.cut),
            title: const Text('Cut'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _confirmDelete(context);
            },
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(BuildContext context) {
    final ctrl = TextEditingController(text: item.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('RENAME'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete'),
        content: Text('Delete "${item.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }
}

class _StorageChip extends StatelessWidget {
  final int pct;
  const _StorageChip({required this.pct});

  @override
  Widget build(BuildContext context) {
    final isWarning = pct >= 85;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isWarning ? AppColors.storageWarning.withOpacity(0.1) : AppColors.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWarning ? AppColors.storageWarning : AppColors.accent,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.pie_chart,
              size: 12,
              color: isWarning ? AppColors.storageWarning : AppColors.accent),
          const SizedBox(width: 3),
          Text(
            '$pct% USED',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isWarning ? AppColors.storageWarning : AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}