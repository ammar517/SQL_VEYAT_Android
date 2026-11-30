# System Monitor — Sistem durumu
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class SystemStatus {
  final bool terminalOnline;
  final bool networkOnline;
  final int activeTasks;
  final int totalTasks;
  final int totalReports;
  final int totalProjects;
  final double storageUsedGB;
  final double storageTotalGB;
  final DateTime lastCheck;

  SystemStatus({
    this.terminalOnline = false,
    this.networkOnline = false,
    this.activeTasks = 0,
    this.totalTasks = 0,
    this.totalReports = 0,
    this.totalProjects = 0,
    this.storageUsedGB = 0,
    this.storageTotalGB = 0,
    required this.lastCheck,
  });
}

class SystemMonitor {
  static final _instance = SystemMonitor._();
  factory SystemMonitor() => _instance;
  SystemMonitor._();

  /// Sistem durumunu topla
  Future<SystemStatus> getStatus() async {
    // Network kontrolü
    bool networkOnline = false;
    try {
      final result = await Process.run('ping', ['-c', '1', '-W', '2', '8.8.8.8']);
      networkOnline = result.exitCode == 0;
    } catch (_) {
      networkOnline = false;
    }

    // Storage
    double usedGB = 0, totalGB = 0;
    try {
      final dir = await getExternalStorageDirectory();
      if (dir != null) {
        final stat = await _getStorageStats(dir.path);
        usedGB = stat['used'] / (1024 * 1024 * 1024);
        totalGB = stat['total'] / (1024 * 1024 * 1024);
      }
    } catch (_) {}

    return SystemStatus(
      terminalOnline: false, // TermuxService tarafından güncellenir
      networkOnline: networkOnline,
      activeTasks: 0,
      totalTasks: 0,
      totalReports: 0,
      totalProjects: 0,
      storageUsedGB: usedGB,
      storageTotalGB: totalGB,
      lastCheck: DateTime.now(),
    );
  }

  Future<Map<String, double>> _getStorageStats(String path) async {
    try {
      final result = await Process.run('df', ['-BG', '--output=used,size', path]);
      if (result.exitCode == 0) {
        final lines = (result.stdout as String).trim().split('\n');
        if (lines.length >= 2) {
          final parts = lines[1].trim().split(RegExp(r'\s+'));
          if (parts.length >= 2) {
            return {
              'used': double.tryParse(parts[0].replaceAll('G', '')) ?? 0,
              'total': double.tryParse(parts[1].replaceAll('G', '')) ?? 0,
            };
          }
        }
      }
    } catch (_) {}
    return {'used': 0, 'total': 0};
  }
}
