import 'dart:io';

import 'package:bing_4all/core/errors/app_exception.dart';
import 'package:bing_4all/platform/macos/macos_monitor_platform.dart';
import 'package:bing_4all/platform/macos/macos_startup_platform.dart';
import 'package:bing_4all/platform/macos/macos_wallpaper_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('bing_4all/macos');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('MacosWallpaperPlatform', () {
    test('envia path e allMonitors no method channel', () async {
      MethodCall? captured;
      messenger.setMockMethodCallHandler(channel, (call) async {
        captured = call;
        return null;
      });

      final temp = File('${Directory.systemTemp.path}/bing4all_mac_wp.jpg');
      await temp.writeAsBytes(const [0xFF, 0xD8, 0xFF, 0xD9]);

      final platform = MacosWallpaperPlatform(channel: channel);
      await platform.setWallpaper(temp.path, allMonitors: false);

      expect(captured?.method, 'setWallpaper');
      expect(captured?.arguments['path'], temp.path);
      expect(captured?.arguments['allMonitors'], isFalse);
    });

    test('falha se o arquivo não existe', () async {
      final platform = MacosWallpaperPlatform(channel: channel);
      expect(
        () => platform.setWallpaper('/tmp/bing4all-missing-wallpaper.jpg'),
        throwsA(isA<ApplyWallpaperException>()),
      );
    });

    test('converte PlatformException em ApplyWallpaperException', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'apply_failed', message: 'negado');
      });

      final temp = File('${Directory.systemTemp.path}/bing4all_mac_wp2.jpg');
      await temp.writeAsBytes(const [0xFF, 0xD8, 0xFF, 0xD9]);

      final platform = MacosWallpaperPlatform(channel: channel);
      expect(
        () => platform.setWallpaper(temp.path),
        throwsA(
          isA<ApplyWallpaperException>().having(
            (e) => e.message,
            'message',
            'negado',
          ),
        ),
      );
    });

    test('detectEnvironment usa o canal e cai para macos', () async {
      messenger.setMockMethodCallHandler(channel, (call) async => 'macos');
      final platform = MacosWallpaperPlatform(channel: channel);
      expect(await platform.detectEnvironment(), 'macos');
    });
  });

  group('MacosMonitorPlatform', () {
    test('mapeia monitores retornados pelo canal', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        return [
          {'id': '1', 'name': 'Built-in', 'isPrimary': true},
          {'id': '2', 'name': 'Dell', 'isPrimary': false},
        ];
      });

      final monitors = await MacosMonitorPlatform(channel: channel).listMonitors();
      expect(monitors, hasLength(2));
      expect(monitors.first.name, 'Built-in');
      expect(monitors.first.isPrimary, isTrue);
      expect(monitors.last.id, '2');
    });
  });

  group('MacosStartupPlatform', () {
    test('escreve LaunchAgent quando SMAppService falha', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'unsupported', message: 'macOS 12');
      });

      final home = await Directory.systemTemp.createTemp('bing4all_home');
      final calls = <List<String>>[];
      final startup = MacosStartupPlatform(
        channel: channel,
        homeDirectory: home.path,
        executablePath: '/Applications/Bing 4All.app/Contents/MacOS/Bing 4All',
        run: (exe, args) async {
          calls.add([exe, ...args]);
          return ProcessResult(0, 0, '', '');
        },
      );

      await startup.setEnabled(true);

      expect(await startup.launchAgentFile.exists(), isTrue);
      final plist = await startup.launchAgentFile.readAsString();
      expect(plist, contains(MacosStartupPlatform.launchAgentLabel));
      expect(plist, contains('/Applications/Bing 4All.app/Contents/MacOS/Bing 4All'));
      expect(calls.first.first, 'launchctl');
      expect(calls.first, contains('load'));
    });

    test('remove LaunchAgent ao desativar', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'unsupported');
      });

      final home = await Directory.systemTemp.createTemp('bing4all_home2');
      final startup = MacosStartupPlatform(
        channel: channel,
        homeDirectory: home.path,
        executablePath: '/bin/echo',
        run: (exe, args) async => ProcessResult(0, 0, '', ''),
      );

      await startup.setEnabled(true);
      expect(await startup.isEnabled(), isTrue);
      await startup.setEnabled(false);
      expect(await startup.launchAgentFile.exists(), isFalse);
      expect(await startup.isEnabled(), isFalse);
    });

    test('não grava LaunchAgent se SMAppService registrar com sucesso', () async {
      messenger.setMockMethodCallHandler(channel, (call) async => null);

      final home = await Directory.systemTemp.createTemp('bing4all_home3');
      final startup = MacosStartupPlatform(
        channel: channel,
        homeDirectory: home.path,
        executablePath: '/bin/echo',
        run: (exe, args) async => ProcessResult(0, 0, '', ''),
      );

      await startup.setEnabled(true);
      expect(await startup.launchAgentFile.exists(), isFalse);
    });
  });
}
