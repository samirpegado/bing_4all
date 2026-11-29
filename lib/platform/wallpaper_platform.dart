import 'dart:io';

import '../core/errors/app_exception.dart';
import 'linux/linux_wallpaper_platform.dart';
import 'macos/macos_wallpaper_platform.dart';

abstract class WallpaperPlatform {
  Future<void> setWallpaper(String imagePath, {bool allMonitors = true});

  Future<String> detectEnvironment();

  static WallpaperPlatform create() {
    if (Platform.isMacOS) return MacosWallpaperPlatform();
    if (Platform.isLinux) return LinuxWallpaperPlatform();
    return UnsupportedWallpaperPlatform();
  }
}

class UnsupportedWallpaperPlatform implements WallpaperPlatform {
  @override
  Future<String> detectEnvironment() async => 'unsupported';

  @override
  Future<void> setWallpaper(String imagePath, {bool allMonitors = true}) {
    throw const UnsupportedDesktopException(
      message: 'Aplicação de wallpaper não suportada nesta plataforma',
    );
  }
}
