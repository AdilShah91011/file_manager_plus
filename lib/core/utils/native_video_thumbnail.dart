import 'dart:typed_data';
import 'package:flutter/services.dart';

class NativeVideoThumbnail {
  NativeVideoThumbnail._();

  static const MethodChannel _channel =
  MethodChannel('file_manager_plus/video_thumbnail');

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