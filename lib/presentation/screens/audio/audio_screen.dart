import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/models/file_item.dart';
import '../../widgets/common/empty_state.dart';
import '../browser/browser_screen.dart';

class AudioScreen extends ConsumerWidget {
  const AudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(audioProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Audio'),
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
                const Icon(Icons.music_note, color: AppColors.iconAudio, size: 20),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: foldersAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
              error: (e, __) => EmptyState(
                icon: Icons.music_note_outlined,
                title: 'Could not load audio',
                errorMessage: '$e',
              ),
              data: (folders) => folders.isEmpty
                  ? const EmptyState(
                      icon: Icons.music_note_outlined,
                      title: 'No audio files found',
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
          leading: const Icon(Icons.music_note, color: AppColors.iconAudio, size: 28),
          title: Text(f.name,
              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
          trailing: Text('(${f.itemCount})',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BrowserScreen(path: f.path, title: f.name)),
          ),
        );
      },
    );
  }
}
