import 'package:flutter/services.dart';

import '../macos_channel.dart';
import '../monitor_platform.dart';

class MacosMonitorPlatform implements MonitorPlatform {
  MacosMonitorPlatform({MethodChannel? channel})
      : _channel = channel ?? macosMethodChannel;

  final MethodChannel _channel;

  @override
  Future<List<MonitorInfo>> listMonitors() async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('listMonitors');
      if (raw == null || raw.isEmpty) {
        return const [
          MonitorInfo(id: 'all', name: 'Todos os monitores', isPrimary: true),
        ];
      }
      return raw.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        return MonitorInfo(
          id: map['id']?.toString() ?? 'unknown',
          name: map['name']?.toString() ?? 'Monitor',
          isPrimary: map['isPrimary'] == true,
        );
      }).toList();
    } on MissingPluginException {
      return const [
        MonitorInfo(id: 'all', name: 'Todos os monitores', isPrimary: true),
      ];
    } on PlatformException {
      return const [
        MonitorInfo(id: 'all', name: 'Todos os monitores', isPrimary: true),
      ];
    }
  }
}
