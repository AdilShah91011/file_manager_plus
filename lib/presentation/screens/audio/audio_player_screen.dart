import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/models/file_item.dart';

/// Full-screen, in-app audio player.
///
/// Plays audio tracks directly inside File Manager Plus instead of handing
/// them off to a third-party music/player app. Supports play/pause,
/// seeking (drag the bar, or +10s / -10s buttons), and skipping to the
/// next/previous track among sibling files in the same folder.
class AudioPlayerScreen extends StatefulWidget {
  final List<FileItem> items;
  final int initialIndex;

  const AudioPlayerScreen({
    super.key,
    required this.items,
    required this.initialIndex,
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  late final AudioPlayer _player;
  late int _currentIndex;
  bool _loading = true;
  String? _error;
  StreamSubscription<ProcessingState>? _completionSub;

  // Guards against a stale/slow load callback landing after the user has
  // already moved to a different track (or retried).
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _player = AudioPlayer();
    _loadCurrent(autoPlay: true);

    _completionSub = _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _playNext();
      }
    });
  }

  FileItem get _current => widget.items[_currentIndex];

  Future<void> _loadCurrent({bool autoPlay = false}) async {
    final myToken = ++_loadToken;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Guard the native call with a timeout — on some low-end devices /
      // OEM ROMs the platform channel can silently hang on a bad or
      // unsupported file instead of throwing, which used to leave the
      // screen spinning forever.
      await _player
          .setFilePath(_current.path)
          .timeout(const Duration(seconds: 15));

      if (myToken != _loadToken) return; // a newer load started meanwhile

      setState(() => _loading = false);

      // IMPORTANT: just_audio's play() future only completes when playback
      // pauses/finishes — NOT when it starts. Awaiting it here would block
      // (and trip our own timeout below) for as long as the song plays, even
      // though playback had already started successfully. So just fire it
      // without awaiting.
      if (autoPlay) {
        _player.play();
      }
    } on TimeoutException {
      if (myToken != _loadToken) return;
      setState(() {
        _loading = false;
        _error = 'Taking too long to load this file. Tap Retry to try again.';
      });
    } catch (e) {
      if (myToken != _loadToken) return;
      setState(() {
        _loading = false;
        _error = 'Could not play this file: $e';
      });
    }
  }

  void _playNext() {
    if (_currentIndex < widget.items.length - 1) {
      setState(() => _currentIndex++);
      _loadCurrent(autoPlay: true);
    } else {
      _player.pause();
      _player.seek(Duration.zero);
    }
  }

  void _playPrevious() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _loadCurrent(autoPlay: true);
    }
  }

  void _seekBy(Duration offset) {
    final total = _player.duration;
    var target = _player.position + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (total != null && target > total) target = total;
    _player.seek(target);
  }

  @override
  void dispose() {
    _completionSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Now Playing'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.iconAudio.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.music_note, size: 84, color: AppColors.iconAudio),
              ),
              const SizedBox(height: 28),
              Text(
                _current.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                FileUtils.formatBytes(_current.size),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 20),
              if (_error != null)
                _buildErrorState()
              else if (_loading)
                const CircularProgressIndicator(color: AppColors.accent)
              else
                _buildProgressAndControls(),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Column(
      children: [
        Text(_error!, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
          onPressed: () => _loadCurrent(autoPlay: true),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _buildProgressAndControls() {
    return Column(
      children: [
        StreamBuilder<Duration>(
          stream: _player.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            final total = _player.duration ?? Duration.zero;
            final maxMs = total.inMilliseconds > 0 ? total.inMilliseconds.toDouble() : 1.0;
            final posMs = position.inMilliseconds.clamp(0, maxMs.toInt()).toDouble();
            return Column(
              children: [
                Slider(
                  activeColor: AppColors.accent,
                  inactiveColor: AppColors.divider,
                  value: posMs,
                  max: maxMs,
                  onChanged: (v) => _player.seek(Duration(milliseconds: v.toInt())),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(position), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      Text(_fmt(total), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 30,
              icon: const Icon(Icons.skip_previous, color: AppColors.textPrimary),
              onPressed: _currentIndex > 0 ? _playPrevious : null,
              tooltip: 'Previous track',
            ),
            IconButton(
              iconSize: 30,
              icon: const Icon(Icons.replay_10, color: AppColors.textPrimary),
              onPressed: () => _seekBy(const Duration(seconds: -10)),
              tooltip: 'Back 10 seconds',
            ),
            const SizedBox(width: 8),
            StreamBuilder<PlayerState>(
              stream: _player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;
                return Container(
                  decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                  child: IconButton(
                    iconSize: 40,
                    color: Colors.white,
                    icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                    onPressed: () => playing ? _player.pause() : _player.play(),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            IconButton(
              iconSize: 30,
              icon: const Icon(Icons.forward_10, color: AppColors.textPrimary),
              onPressed: () => _seekBy(const Duration(seconds: 10)),
              tooltip: 'Forward 10 seconds',
            ),
            IconButton(
              iconSize: 30,
              icon: const Icon(Icons.skip_next, color: AppColors.textPrimary),
              onPressed: _currentIndex < widget.items.length - 1 ? _playNext : null,
              tooltip: 'Next track',
            ),
          ],
        ),
      ],
    );
  }
}