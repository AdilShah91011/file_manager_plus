import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/providers/storage_analyzer_provider.dart'; // 🌟 import dynamic provider

class StorageAnalysisScreen extends ConsumerWidget {
  const StorageAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🌟 Watch our dynamic computing engine states
    final analysisAsync = ref.watch(realStorageAnalysisProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Storage Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(realStorageAnalysisProvider), // Pulldown forced updates trigger
          ),
        ],
      ),
      body: analysisAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (err, _) => Center(child: Text("Failed to map storage indices: $err", style: const TextStyle(color: Colors.red))),
        data: (data) {
          final usedPercent = data.totalSpaceGB > 0 ? (data.usedSpaceGB / data.totalSpaceGB) : 0.0;

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // 1. Dynamic main storage card
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StorageSummary(
                      freeLabel: "${data.freeSpaceGB.toStringAsFixed(2)} GB",
                      pct: usedPercent,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                            icon: Icons.image,
                            iconColor: AppColors.iconImages,
                            label: '${data.imagesSizeGB.toStringAsFixed(2)} GB',
                            sublabel: 'Images'),
                        _StatItem(
                            icon: Icons.music_note,
                            iconColor: AppColors.iconAudio,
                            label: '${data.audioSizeGB.toStringAsFixed(2)} GB',
                            sublabel: 'Audio'),
                        _StatItem(
                            icon: Icons.videocam,
                            iconColor: AppColors.iconVideos,
                            label: '${data.videoSizeGB.toStringAsFixed(2)} GB',
                            sublabel: 'Videos'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(
                            icon: Icons.article,
                            iconColor: AppColors.iconDocuments,
                            label: '${data.docSizeGB.toStringAsFixed(1)} MB',
                            sublabel: 'Documents'),
                        _StatItem(
                            icon: Icons.folder_zip,
                            iconColor: Colors.brown,
                            label: '${data.archiveSizeGB.toStringAsFixed(2)} GB',
                            sublabel: 'Archives'),
                        _StatItem(
                            icon: Icons.more_horiz,
                            iconColor: AppColors.textSecondary,
                            label: '${data.othersSizeGB.toStringAsFixed(2)} GB',
                            sublabel: 'Others'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 2. Apps Usage Permissions section layout
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Apps',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    const Text('Allow usage access to see how much space is being used by apps.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.accent),
                      ),
                      child: const Text('PERMIT USAGE ACCESS', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3. Dynamic Large files Card binding
              _SectionCard(
                title: 'Large files',
                accentText: '${data.largeFilesTotalGB.toStringAsFixed(2)} GB',
                subtitle: 'Files larger than 10 MB',
                children: data.largeFiles.take(3).map((file) {
                  final name = file.path.split('/').last;
                  final pathString = file.path.replaceAll('/storage/emulated/0', '');
                  final sizeString = FileUtils.formatBytes(file.lengthSync());
                  return _LargeFileItem(name: name, path: pathString, size: sizeString);
                }).toList(),
              ),
              const SizedBox(height: 12),

              // 4. Cache management static card logic framework
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cache files',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    const Text('Cache files are temporary files that are stored by the apps',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: () {},
                        child: const Text('CLEAR', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 5. Dynamic Duplicate downloads tracking rendering
              _SectionCard(
                title: 'Duplicate downloads',
                accentText: '${data.duplicateTotalMB.toStringAsFixed(2)} MB',
                children: data.duplicateDownloads.isEmpty
                    ? [const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text("No duplicate downloads found.", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)))]
                    : data.duplicateDownloads.take(2).map((file) {
                  final name = file.path.split('/').last;
                  final sizeString = FileUtils.formatBytes(file.lengthSync());
                  return _LargeFileItem(name: name, path: '/Download', size: sizeString);
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

// ─── Sub-widgets (Remains streamlined with clean structural variables) ───────

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: child,
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String accentText;
  final String? subtitle;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.accentText,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(width: 6),
              Text(accentText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent)),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 10),
          ...children,
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text('MORE', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StorageSummary extends StatelessWidget {
  final String freeLabel;
  final double pct;

  const _StorageSummary({required this.freeLabel, required this.pct});

  @override
  Widget build(BuildContext context) {
    final pctLabel = '${(pct * 100).round()}%';
    final isWarning = pct >= 0.85;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Main storage ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            Text('$freeLabel free', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accent)),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(pctLabel, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: AppColors.divider,
            color: isWarning ? AppColors.storageWarning : AppColors.accent,
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String sublabel;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text(sublabel, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}

class _LargeFileItem extends StatelessWidget {
  final String name;
  final String path;
  final String size;

  const _LargeFileItem({
    required this.name,
    required this.path,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.divider),
            ),
            child: const Icon(Icons.insert_drive_file, size: 22, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(path, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(size, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}