import 'dart:io';

import 'package:flutter/services.dart';

import '../../core/errors/app_exception.dart';
import '../macos_channel.dart';
import '../wallpaper_platform.dart';

class MacosWallpaperPlatform implements WallpaperPlatform {
  MacosWallpaperPlatform({MethodChannel? channel})
      : _channel = channel ?? macosMethodChannel;

  final MethodChannel _channel;

  @override
  Future<String> detectEnvironment() async {
    try {
      final env = await _channel.invokeMethod<String>('detectEnvironment');
      return env ?? 'macos';
    } on MissingPluginException {
      return 'macos';
    } on PlatformException {
      return 'macos';
    }
  }

  @override
  Future<void> setWallpaper(String imagePath, {bool allMonitors = true}) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw ApplyWallpaperException(message: 'Arquivo não encontrado: $imagePath');
    }

    try {
      await _channel.invokeMethod<void>('setWallpaper', {
        'path': imagePath,
        'allMonitors': allMonitors,
      });
    } on MissingPluginException {
      throw const UnsupportedDesktopException(
        message: 'Plugin nativo macOS indisponível',
      );
    } on PlatformException catch (e) {
      throw ApplyWallpaperException(
        message: e.message ?? 'Falha ao aplicar no monitor',
        cause: e,
      );
    }
  }
}
