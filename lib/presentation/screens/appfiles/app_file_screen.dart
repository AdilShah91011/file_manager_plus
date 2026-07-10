import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:installed_apps/installed_apps.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/providers/apps_provider.dart';

class ApkFileScreen extends ConsumerWidget {
  const ApkFileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Apps'),
          bottom: const TabBar(
            indicatorColor: AppColors.accent,
            labelColor: AppColors.premium,
            unselectedLabelColor: AppColors.appBarIcon,
            tabs: [
              Tab(text: 'Installed App'),
              Tab(text: 'Downloaded APK'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _InstalledAppsTab(),
            _DownloadedApksTab(),
          ],
        ),
      ),
    );
  }
}

// ── 1st Tab: Installed Apps ──────────────────────────────────────────────────
// Sirf screen ke 1st Tab (_InstalledAppsTab) ko isse replace karein:
class _InstalledAppsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final installedAsync = ref.watch(installedAppsProvider);

    return installedAsync.when(
      data: (apps) {
        if (apps.isEmpty) {
          return const Center(child: Text('No installed applications found.'));
        }
        return ListView.separated(
          itemCount: apps.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final app = apps[index];
            return ListTile(
              leading: app.icon != null
                  ? Image.memory(app.icon!, width: 42, height: 42)
                  : const Icon(Icons.android, color: Colors.green, size: 42),
              title: Text(app.name ?? 'Unknown App', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              subtitle: Text(
                "${app.versionName ?? ''} (${app.packageName ?? ''})",
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),              trailing: IconButton(
                icon: const Icon(Icons.open_in_new, size: 20, color: AppColors.textSecondary),
                onPressed: () => InstalledApps.startApp(app.packageName ?? ''),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (err, _) => Center(child: Text('Error loading apps: $err')),
    );
  }
}
// ── 2nd Tab: Downloaded APK Files ────────────────────────────────────────────
class _DownloadedApksTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadedAsync = ref.watch(downloadedApksProvider);

    return downloadedAsync.when(
      data: (files) {
        if (files.isEmpty) {
          return const Center(child: Text('No standalone APK files found.'));
        }
        return ListView.separated(
          itemCount: files.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final file = files[index];
            final fileName = file.path.split('/').last;
            final fileSize = FileUtils.formatBytes(file.lengthSync());

            return ListTile(
              leading: const Icon(Icons.install_mobile, color: Colors.orange, size: 40),
              title: Text(fileName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(fileSize, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              trailing: IconButton(
                icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                onPressed: () {
                  // Custom dynamic settings panel open sheet standard handling structure
                },
              ),
              onTap: () {
                // Future Implementation: Open APK installer intent flow
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      error: (err, _) => Center(child: Text('Error scanning APK files: $err')),
    );
  }
}