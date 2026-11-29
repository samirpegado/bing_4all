import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../macos_channel.dart';
import '../startup_platform.dart';

/// Login item via `SMAppService` (macOS 13+) with LaunchAgent fallback.
class MacosStartupPlatform implements StartupPlatform {
  MacosStartupPlatform({
    MethodChannel? channel,
    String? homeDirectory,
    String? executablePath,
    Future<ProcessResult> Function(String, List<String>)? run,
  })  : _channel = channel ?? macosMethodChannel,
        _homeDirectory = homeDirectory ?? Platform.environment['HOME'] ?? '',
        _executablePath = executablePath ?? Platform.resolvedExecutable,
        _run = run ?? Process.run;

  static const launchAgentLabel = 'com.samirpegado.bing4all';

  final MethodChannel _channel;
  final String _homeDirectory;
  final String _executablePath;
  final Future<ProcessResult> Function(String executable, List<String> arguments)
      _run;

  File get launchAgentFile {
    return File(
      p.join(_homeDirectory, 'Library', 'LaunchAgents', '$launchAgentLabel.plist'),
    );
  }

  @override
  Future<void> installIcon() async {}

  @override
  Future<bool> isEnabled() async {
    try {
      final native = await _channel.invokeMethod<bool>('isLoginItemEnabled');
      if (native == true) return true;
    } on MissingPluginException {
      // Fallback below.
    } on PlatformException {
      // Fallback below.
    }
    return launchAgentFile.exists();
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    var nativeOk = false;
    try {
      await _channel.invokeMethod<void>('setLoginItemEnabled', {
        'enabled': enabled,
      });
      nativeOk = true;
    } on MissingPluginException {
      nativeOk = false;
    } on PlatformException {
      nativeOk = false;
    }

    if (nativeOk && enabled) {
      await _removeLaunchAgent();
      return;
    }

    await _setLaunchAgent(enabled);
  }

  Future<void> _setLaunchAgent(bool enabled) async {
    if (!enabled) {
      await _removeLaunchAgent();
      return;
    }

    if (_homeDirectory.isEmpty) return;
    await launchAgentFile.parent.create(recursive: true);
    await launchAgentFile.writeAsString(_plistContents(_executablePath));
    await _run('launchctl', ['load', '-w', launchAgentFile.path]);
  }

  Future<void> _removeLaunchAgent() async {
    if (await launchAgentFile.exists()) {
      await _run('launchctl', ['unload', '-w', launchAgentFile.path]);
      if (await launchAgentFile.exists()) {
        await launchAgentFile.delete();
      }
    }
  }

  static String _plistContents(String executable) {
    return '''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$launchAgentLabel</string>
	<key>ProgramArguments</key>
	<array>
		<string>$executable</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>KeepAlive</key>
	<false/>
</dict>
</plist>
''';
  }
}
