import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/providers/favorites_provider.dart';
import '../../../data/providers/recycle_provider.dart';
import '../../widgets/common/empty_state.dart';

/// Shows favorites that were removed from the drawer's Favorites list.
/// Items sit here until the user restores them (back to Favorites) or
/// deletes them permanently.
class RecycleBinScreen extends ConsumerWidget {
  const RecycleBinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recycled = ref.watch(recycleBinProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Recycle Bin'),
        actions: [
          if (recycled.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Empty Recycle Bin',
              onPressed: () => _confirmEmptyBin(context, ref),
            ),
        ],
      ),
      body: recycled.isEmpty
          ? const EmptyState(
        icon: Icons.delete_outline,
        title: 'Recycle Bin is empty',
        errorMessage: 'Favorites you remove will show up here so you can restore them later.',
      )
          : ListView.separated(
        itemCount: recycled.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
        itemBuilder: (_, i) {
          final item = recycled[i];
          return ListTile(
            leading: const Icon(Icons.folder_off_outlined, color: AppColors.textSecondary),
            title: Text(item.name, style: const TextStyle(fontSize: 14)),
            subtitle: Text(
              'Removed ${FileUtils.formatDate(item.removedAt)}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.restore, color: AppColors.accent),
                  tooltip: 'Restore',
                  onPressed: () => _restore(context, ref, item.path),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                  tooltip: 'Delete forever',
                  onPressed: () => _confirmDeleteForever(context, ref, item.path, item.name),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _restore(BuildContext context, WidgetRef ref, String path) {
    final item = ref.read(recycleBinProvider.notifier).takeOut(path);
    if (item != null) {
      ref.read(favoritesProvider.notifier).add(item.path, item.name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${item.name}" restored to Favorites')),
      );
    }
  }

  void _confirmDeleteForever(BuildContext context, WidgetRef ref, String path, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete forever'),
        content: Text('Permanently remove "$name" from the Recycle Bin? This only removes the shortcut, not the actual files on your device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              ref.read(recycleBinProvider.notifier).takeOut(path);
              Navigator.pop(context);
            },
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  void _confirmEmptyBin(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Empty Recycle Bin'),
        content: const Text('Permanently remove all items from the Recycle Bin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              ref.read(recycleBinProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: const Text('EMPTY'),
          ),
        ],
      ),
    );
  }
}