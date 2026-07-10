import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Calls into native Android code (see MainActivity.kt) to generate a real
/// video thumbnail frame using MediaMetadataRetriever. This replaces the
/// third-party `video_thumbnail` plugin, whose Gradle build script is
/// incompatible with newer Android Gradle Plugin versions.
class NativeVideoThumbnail {
  NativeVideoThumbnail._();

  static const MethodChannel _channel =
  MethodChannel('file_manager_plus/video_thumbnail');

  /// Returns JPEG bytes for a thumbnail frame of the video at [path], or
  /// null if generation failed (corrupt file, unsupported codec, etc).
  static Future<Uint8List?> getThumbnail(
      String path, {
        int maxWidth = 200,
        int quality = 60,
      }) async {
    try {
      final result = await _channel.invokeMethod<Uint8List>(
        'getVideoThumbnail',
        {
          'path': path,
          'maxWidth': maxWidth,
          'quality': quality,
        },
      );
      return result;
    } catch (_) {
      return null;
    }
  }
}