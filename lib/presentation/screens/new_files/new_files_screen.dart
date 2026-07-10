import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/models/file_item.dart';
import '../../widgets/common/storage_icon.dart';
import '../../widgets/common/empty_state.dart';

class NewFilesScreen extends ConsumerWidget {
  const NewFilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filesAsync = ref.watch(newFilesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('New files'),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Breadcrumb
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.home, color: Colors.red, size: 20),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 16, color: AppColors.textSecondary),
                const Icon(Icons.access_time, color: AppColors.iconNewFiles, size: 20),
                const Spacer(),
                TextButton(
                  onPressed: () {},
                  child: const Text('CLEAR',
                      style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filesAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
              error: (e, __) => EmptyState(
                icon: Icons.access_time,
                title: 'Could not load new files',
                errorMessage: '$e',
              ),
              data: (files) => files.isEmpty
                  ? const EmptyState(
                      icon: Icons.access_time,
                      title: 'No new files in the last 7 days',
                    )
                  : _buildGroupedList(files),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(List<FileItem> files) {
    // Group by date
    final grouped = groupBy(files, (f) => _dateKey(f.modified));
    return ListView(
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Text(entry.key,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary)),
            ),
            ...entry.value.map((item) => _NewFileTile(item: item)),
          ],
        );
      }).toList(),
    );
  }

  String _dateKey(DateTime d) {
    return DateFormat('MMM d, yyyy').format(d);
  }
}

class _NewFileTile extends StatelessWidget {
  final FileItem item;
  const _NewFileTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: SizedBox(
        width: 36, height: 36,
        child: FileTypeIcon(item: item, size: 28),
      ),
      title: Text(item.name,
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis),
      subtitle: Text(FileUtils.formatBytes(item.size),
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      trailing: Text(item.dateLabel,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
    );
  }
}


