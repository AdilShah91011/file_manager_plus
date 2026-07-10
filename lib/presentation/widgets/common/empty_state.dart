import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/file_system_provider.dart';

/// Shown instead of the old hardcoded "mock data" whenever a category
/// (images/videos/audio/documents/new files) has nothing to show — either
/// because storage permission hasn't been granted yet, or because the
/// device genuinely has no matching files.
class EmptyState extends ConsumerWidget {
  final IconData icon;
  final String title;
  final String? errorMessage;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissionAsync = ref.watch(storagePermissionProvider);
    final permissionDenied = permissionAsync.maybeWhen(
      data: (granted) => !granted,
      orElse: () => false,
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              permissionDenied ? 'Storage permission needed' : title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              permissionDenied
                  ? 'File Manager + needs access to your device storage to show your real files.'
                  : (errorMessage ?? 'No files found on your device yet.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            if (permissionDenied) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final notifier = ref.read(storagePermissionProvider.notifier);
                  final permanentlyDenied = await notifier.isPermanentlyDenied();
                  if (permanentlyDenied) {
                    await notifier.openSettings();
                  } else {
                    await notifier.request();
                  }
                },
                child: const Text('Grant access'),
              ),
            ] else ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => ref.invalidate(storagePermissionProvider),
                child: const Text('Refresh'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
