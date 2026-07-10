import 'package:file_manager_plus/presentation/screens/premium/upgrade_premium.dart';
import 'package:file_manager_plus/presentation/screens/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../core/utils/file_utils.dart';
import '../../widgets/drawer/app_drawer.dart';
import '../appfiles/app_file_screen.dart';
import '../browser/browser_screen.dart';
import '../storage_analysis/storage_analysis_screen.dart';
import '../images/images_screen.dart';
import '../audio/audio_screen.dart';
import '../videos/videos_screen.dart';
import '../documents/documents_screen.dart';
import '../new_files/new_files_screen.dart';
import '../cloud/cloud_screen.dart';
import '../remote/remote_screen.dart';
import '../access_network/access_network_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageAsync = ref.watch(storageInfoProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('File Manager +'),
        actions: [
          IconButton(
            icon: const Icon(Icons.workspace_premium, color: AppColors.premium),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const UpgradePremiumScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showOverflowMenu(context, ref), // ref pass kiya taaki refresh chal sake
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        children: [
          // ── Row 1: Main storage | Downloads | Storage Analysis ──────────
          _TopRow(storageAsync: storageAsync),
          const SizedBox(height: 16),
          // ── Row 2: Images | Audio | Videos ──────────────────────────────
// ── Row 2: Images | Audio | Videos ──────────────────────────────
          Row(
            children: [
              _CategoryCard(
                icon: const Icon(Icons.image, color: AppColors.iconImages, size: 38),
                label: 'Images',
                onTap: () => _push(context, const ImagesScreen()),
              ),
              _CategoryCard(
                icon: const Icon(Icons.music_note, color: AppColors.iconAudio, size: 38),
                label: 'Audio',
                onTap: () => _push(context, const AudioScreen()),
              ),
              const SizedBox(width: 10),
              _CategoryCard(
                icon: const Icon(Icons.videocam, color: AppColors.iconVideos, size: 38),
                label: 'Videos',
                onTap: () => _push(context, const VideosScreen()), // Ye pehle se connected hai
              ),
            ],
          ),
          const SizedBox(height: 10),
          // ── Row 3: Documents | Apps | New files ─────────────────────────
          Row(
            children: [
              _CategoryCard(
                icon: const Icon(Icons.article, color: AppColors.iconDocuments, size: 38),
                label: 'Documents',
                onTap: () => _push(context, const DocumentsScreen()),
              ),
              const SizedBox(width: 10),
              // Row 3 ke andar Apps card ko update karein:
              _CategoryCard(
                icon: const Icon(Icons.android, color: AppColors.iconApps, size: 38),
                label: 'Apps',
                onTap: () => _push(context, const ApkFileScreen()), // 🌟 Connected here
              ),
              const SizedBox(width: 10),
              _CategoryCard(
                icon: const Icon(Icons.access_time, color: AppColors.iconNewFiles, size: 38),
                label: 'New files',
                onTap: () => _push(context, const NewFilesScreen()),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // ── Row 4: Cloud | Remote | Access from ─────────────────────────
          Row(
            children: [
              _CategoryCard(
                icon: const Icon(Icons.cloud, color: AppColors.iconCloud, size: 38),
                label: 'Cloud',
                onTap: () => _push(context, const CloudScreen()),
              ),
              const SizedBox(width: 10),
              _CategoryCard(
                icon: const Icon(Icons.computer, color: AppColors.iconRemote, size: 38),
                label: 'Remote',
                onTap: () => _push(context, const RemoteScreen()),
              ),
              const SizedBox(width: 10),
              _CategoryCard(
                icon: const Icon(Icons.devices, color: AppColors.iconAccess, size: 38),
                label: 'Access from...',
                onTap: () => _push(context, const AccessNetworkScreen()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _showOverflowMenu(BuildContext context, WidgetRef ref) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;

    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset(button.size.width, 56), ancestor: overlay),
        button.localToGlobal(Offset(button.size.width, 56), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<String>(
      context: context,
      position: position,
      items: [
        PopupMenuItem<String>(
          value: 'settings',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          },
          child: const Row(
            children: [
              Icon(Icons.settings, color: AppColors.textSecondary),
              SizedBox(width: 12),
              Text('Settings'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'analyze',
          child: Row(
            children: [
              Icon(Icons.analytics_outlined, color: AppColors.textSecondary),
              SizedBox(width: 12),
              Text('Analyze'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'refresh',
          child: Row(
            children: [
              Icon(Icons.refresh, color: AppColors.textSecondary),
              SizedBox(width: 12),
              Text('Refresh'),
            ],
          ),
        ),
      ],
      elevation: 8,
    ).then((value) {
      if (value == null) return;

      switch (value) {
        case 'analyze':
          _push(context, const StorageAnalysisScreen());
          break;
        case 'refresh':
        // Saare providers ko clear karke database force reload karne ke liye invalidate run kiya
          ref.invalidate(storageInfoProvider);
          ref.invalidate(downloadsStatsProvider);
          ref.invalidate(imagesProvider);
          ref.invalidate(audioProvider);
          ref.invalidate(videosProvider);
          ref.invalidate(documentsProvider);
          ref.invalidate(newFilesProvider);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage list refreshed successfully!'), duration: Duration(seconds: 1)),
          );
          break;
      }
    });
  }
}

// ─── Top row ─────────────────────────────────────────────────────────────────
class _TopRow extends ConsumerWidget {
  final AsyncValue storageAsync;
  const _TopRow({required this.storageAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BrowserScreen(
                  path: '/storage/emulated/0',
                  title: 'Main storage',
                ),
              ),
            ),
            child: storageAsync.when(
              data: (info) => _StorageCard(info: info),
              loading: () => const _StorageCard(info: null),
              error: (_, __) => const _StorageCard(info: null),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BrowserScreen(
                  path: '/storage/emulated/0/Download',
                  title: 'Downloads',
                ),
              ),
            ),
            child: Consumer(
              builder: (context, ref, _) {
                final statsAsync = ref.watch(downloadsStatsProvider);
                return _DownloadsCard(statsAsync: statsAsync);
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StorageAnalysisScreen()),
            ),
            child: storageAsync.when(
              data: (info) => _StorageAnalysisCard(info: info),
              loading: () => const _StorageAnalysisCard(info: null),
              error: (_, __) => const _StorageAnalysisCard(info: null),
            ),
          ),
        ),
      ],
    );
  }
}

class _StorageCard extends StatelessWidget {
  final dynamic info;
  const _StorageCard({this.info});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: const Icon(Icons.storage, size: 36, color: Colors.grey),
        ),
        const SizedBox(height: 6),
        const Text('Main storage',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        Text(
          info != null ? '${info.usedLabel} / ${info.totalLabel}' : '--- / ---',
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _DownloadsCard extends StatelessWidget {
  final AsyncValue<FolderStats> statsAsync;
  const _DownloadsCard({required this.statsAsync});

  @override
  Widget build(BuildContext context) {
    final label = statsAsync.when(
      data: (s) => '${FileUtils.formatBytes(s.totalBytes)} (${s.fileCount})',
      loading: () => '--- (-)',
      error: (_, __) => '--- (-)',
    );
    return Column(
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: const Icon(Icons.download, size: 36, color: AppColors.folderAmber),
        ),
        const SizedBox(height: 6),
        const Text('Downloads',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _StorageAnalysisCard extends StatelessWidget {
  final dynamic info;
  const _StorageAnalysisCard({this.info});

  @override
  Widget build(BuildContext context) {
    final pct = info?.usedPercent ?? 0.87;
    return Column(
      children: [
        SizedBox(
          width: 64, height: 64,
          child: CustomPaint(painter: _PieChartPainter(used: pct)),
        ),
        const SizedBox(height: 6),
        const Text('Storage Anal...',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('${(pct * 100).round()}% used', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final double used;
  const _PieChartPainter({required this.used});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.45;
    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = Colors.grey.shade600;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -1.5708, 2 * 3.14159 * used, true, paint);

    paint.color = Colors.grey.shade300;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -1.5708 + 2 * 3.14159 * used, 2 * 3.14159 * (1 - used), true, paint);
  }

  @override
  bool shouldRepaint(_PieChartPainter old) => old.used != used;
}

class _CategoryCard extends StatelessWidget {
  final Widget icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;

  const _CategoryCard({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: const [
                  BoxShadow(color: Color(0x0A000000), blurRadius: 3, offset: Offset(0, 1))
                ],
              ),
              child: Center(child: icon),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null)
              Text(subtitle!,
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}