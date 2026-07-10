import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/native_video_thumbnail.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/models/file_item.dart';
import '../../widgets/common/empty_state.dart';
import '../browser/browser_screen.dart';

class VideosScreen extends ConsumerWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(videosProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Videos'),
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
                const Icon(Icons.videocam, color: AppColors.iconVideos, size: 20),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: foldersAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent)),
              error: (e, __) => EmptyState(
                icon: Icons.videocam_outlined,
                title: 'Could not load videos',
                errorMessage: '$e',
              ),
              data: (folders) => folders.isEmpty
                  ? const EmptyState(
                icon: Icons.videocam_outlined,
                title: 'No videos found',
              )
                  : _VideoGrid(folders: folders),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoGrid extends ConsumerWidget {
  final List<FileItem> folders;
  const _VideoGrid({required this.folders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.75,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: folders.length,
      itemBuilder: (_, i) => _VideoFolderTile(
        name: '${folders[i].name} (${folders[i].itemCount})',
        count: folders[i].itemCount,
        path: folders[i].path,
        previewPath: folders[i].previewPath,
      ),
    );
  }
}

class _VideoFolderTile extends StatelessWidget {
  final String name;
  final int count;
  final String path;
  final String? previewPath;
  const _VideoFolderTile({
    required this.name,
    required this.count,
    required this.path,
    this.previewPath,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (path.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _VideoFolderScreen(path: path, name: name),
            ),
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: VideoThumbnailImage(path: previewPath),
                ),
                // Play button overlay
                Center(
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white54, width: 1),
                    ),
                    child: const Icon(Icons.play_arrow, size: 16, color: Colors.white),
                  ),
                ),
                // Folder badge
                Positioned(
                  bottom: 4, right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.folder, size: 10, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            name,
            style: const TextStyle(fontSize: 10, color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─── Video player ─────────────────────────────────────────────────────────────
class VideoPlayerScreen extends StatefulWidget {
  final String path;
  final String title;
  const VideoPlayerScreen({super.key, required this.path, required this.title});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _vpc;
  ChewieController? _chewie;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final file = File(widget.path);
    if (!await file.exists()) {
      setState(() => _error = 'File not found:\n${widget.path}');
      return;
    }
    _vpc = VideoPlayerController.file(file);
    try {
      await _vpc.initialize();
      if (!mounted) return;
      setState(() {
        _chewie = ChewieController(
          videoPlayerController: _vpc,
          autoPlay: true,
          looping: false,
          allowFullScreen: true,
          allowPlaybackSpeedChanging: true,
          materialProgressColors: ChewieProgressColors(
            playedColor: AppColors.accent,
            handleColor: AppColors.accent,
            bufferedColor: AppColors.accentLight.withOpacity(0.4),
            backgroundColor: Colors.white24,
          ),
          errorBuilder: (context, message) => Center(
            child: Text(message, style: const TextStyle(color: Colors.white70)),
          ),
        );
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not play this video:\n$e');
    }
  }

  @override
  void dispose() {
    _vpc.dispose();
    _chewie?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.title,
            style: const TextStyle(fontSize: 14), overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Center(
        child: _error != null
            ? Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        )
            : _chewie != null
            ? Chewie(controller: _chewie!)
            : const CircularProgressIndicator(color: AppColors.accent),
      ),
    );
  }
}

class _VideoFolderScreen extends ConsumerWidget {
  final String path;
  final String name;
  const _VideoFolderScreen({required this.path, required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_vert),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<List<FileItem>>(
        future: _loadVideos(),
        builder: (_, snap) {
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(
                child: Text('No videos found',
                    style: TextStyle(color: AppColors.textSecondary)));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.75,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _SingleVideoTile(item: items[i]),
          );
        },
      ),
    );
  }

  Future<List<FileItem>> _loadVideos() async {
    try {
      final dir = Directory(path);
      final entities = await dir.list().toList();
      return entities
          .whereType<File>()
          .where((f) => ['mp4', 'mkv', 'avi', 'mov', 'webm', '3gp']
          .contains(f.path.split('.').last.toLowerCase()))
          .map((f) => FileItem.fromEntity(f))
          .toList();
    } catch (_) {
      return [];
    }
  }
}

class _SingleVideoTile extends StatelessWidget {
  final FileItem item;
  const _SingleVideoTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              VideoPlayerScreen(path: item.path, title: item.name),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  VideoThumbnailImage(path: item.path),
                  const Center(
                    child: Icon(Icons.play_circle_outline,
                        size: 32, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.name,
            style: const TextStyle(fontSize: 10, color: AppColors.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Generates and caches a real thumbnail frame for a video file on-device
/// via a native Android MethodChannel (MediaMetadataRetriever) — see
/// MainActivity.kt and NativeVideoThumbnail.
class VideoThumbnailImage extends StatefulWidget {
  final String? path;
  const VideoThumbnailImage({super.key, required this.path});

  @override
  State<VideoThumbnailImage> createState() => _VideoThumbnailImageState();
}

class _VideoThumbnailImageState extends State<VideoThumbnailImage> {
  static final Map<String, Uint8List?> _cache = {};
  Uint8List? _bytes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant VideoThumbnailImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _load();
  }

  Future<void> _load() async {
    final path = widget.path;
    if (path == null || path.isEmpty) {
      setState(() {
        _bytes = null;
        _loading = false;
      });
      return;
    }
    if (_cache.containsKey(path)) {
      setState(() {
        _bytes = _cache[path];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final bytes = await NativeVideoThumbnail.getThumbnail(
        path,
        maxWidth: 200,
        quality: 60,
      );
      _cache[path] = bytes;
      if (mounted) {
        setState(() {
          _bytes = bytes;
          _loading = false;
        });
      }
    } catch (_) {
      _cache[path] = null;
      if (mounted) {
        setState(() {
          _bytes = null;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(color: Colors.grey.shade300);
    }
    if (_bytes == null) {
      return Container(
        color: Colors.grey.shade800,
        child: const Center(
          child: Icon(Icons.videocam, size: 28, color: Colors.grey),
        ),
      );
    }
    return Image.memory(_bytes!, fit: BoxFit.cover);
  }
}