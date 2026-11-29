import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// Desktop window lifecycle helper.
///
/// Linux: closing the window hides the process so auto-update can continue.
/// macOS: the app stays in the Dock; closing the window quits. The status item
/// in the menu bar remains as a shortcut. Full AppIndicator tray on Linux still
/// requires `libayatana-appindicator3-dev`.
class TrayController with WindowListener {
  Future<void> init() async {
    if (kIsWeb || !(Platform.isLinux || Platform.isMacOS)) return;

    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(440, 720),
      minimumSize: Size(380, 560),
      center: true,
      title: 'Bing 4All',
      skipTaskbar: false,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setTitle('Bing 4All');
      await windowManager.setSkipTaskbar(false);
      if (Platform.isLinux) {
        await _setWindowIcon();
      }
      await windowManager.show();
      await windowManager.focus();
    });

    windowManager.addListener(this);
  }

  Future<void> _setWindowIcon() async {
    const candidates = <String>[
      '/usr/share/bing-4all/data/app_icon.png',
      '/usr/share/icons/hicolor/128x128/apps/bing-4all.png',
      '/usr/share/icons/hicolor/48x48/apps/bing-4all.png',
    ];
    for (final path in candidates) {
      if (await File(path).exists()) {
        try {
          await windowManager.setIcon(path);
          return;
        } catch (_) {}
      }
    }
    try {
      await windowManager.setIcon('assets/app_icon.png');
    } catch (_) {}
  }

  @override
  void onWindowClose() async {
    if (Platform.isMacOS) {
      await windowManager.destroy();
      return;
    }
    await windowManager.hide();
  }

  Future<void> dispose() async {
    windowManager.removeListener(this);
  }
}
