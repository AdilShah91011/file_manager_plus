import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/models/file_item.dart';
import '../../widgets/common/empty_state.dart';
import '../browser/browser_screen.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(documentsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Documents'),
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
                const Icon(Icons.article, color: AppColors.iconDocuments, size: 20),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: foldersAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
              error: (e, __) => EmptyState(
                icon: Icons.article_outlined,
                title: 'Could not load documents',
                errorMessage: '$e',
              ),
              data: (folders) => folders.isEmpty
                  ? const EmptyState(
                      icon: Icons.article_outlined,
                      title: 'No documents found',
                    )
                  : _buildList(context, folders),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<FileItem> folders) {
    return ListView.separated(
      itemCount: folders.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
      itemBuilder: (_, i) {
        final f = folders[i];
        return ListTile(
          leading: const Icon(Icons.folder, color: AppColors.folderAmber, size: 36),
          title: Text(f.name,
              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
          subtitle: Text(f.sizeLabel,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          trailing: Text(f.dateLabel,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BrowserScreen(path: f.path, title: f.name),
            ),
          ),
        );
      },
    );
  }
}
