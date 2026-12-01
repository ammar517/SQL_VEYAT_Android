// Oturum Deposu — arka plan süreç durumu (uygulama yeniden açıldığında kalır)
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

enum SessionStatus { running, completed, failed, stopped }

class SessionRecord {
  final String id;
  final String command;
  final String title;
  final DateTime startedAt;
  DateTime? endedAt;
  SessionStatus status;
  int exitCode;

  SessionRecord({
    required this.id,
    required this.command,
    required this.title,
    required this.startedAt,
    this.endedAt,
    this.status = SessionStatus.running,
    this.exitCode = 0,
  });

  Duration get duration => (endedAt ?? DateTime.now()).difference(startedAt);

  Map<String, dynamic> toMap() => {
        'id': id,
        'command': command,
        'title': title,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'status': status.name,
        'exitCode': exitCode,
      };

  factory SessionRecord.fromMap(Map<String, dynamic> m) => SessionRecord(
        id: m['id'] as String,
        command: m['command'] as String,
        title: m['title'] as String? ?? m['command'] as String,
        startedAt: DateTime.parse(m['startedAt'] as String),
        endedAt: m['endedAt'] != null
            ? DateTime.parse(m['endedAt'] as String)
            : null,
        status: SessionStatus.values.firstWhere(
          (e) => e.name == m['status'],
          orElse: () => SessionStatus.completed,
        ),
        exitCode: (m['exitCode'] as num?)?.toInt() ?? 0,
      );
}

class SessionStore {
  static final _i = SessionStore._();
  factory SessionStore() => _i;
  SessionStore._();

  final List<SessionRecord> _records = [];
  final _controller = StreamController<List<SessionRecord>>.broadcast();

  Stream<List<SessionRecord>> get stream => _controller.stream;
  List<SessionRecord> get records => List.unmodifiable(_records);
  int get runningCount =>
      _records.where((r) => r.status == SessionStatus.running).length;

  SessionRecord start(String command, {String? title}) {
    final r = SessionRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      command: command,
      title: title ?? command,
      startedAt: DateTime.now(),
    );
    _records.insert(0, r);
    if (_records.length > 60) _records.removeRange(60, _records.length);
    _notify();
    _persist();
    return r;
  }

  void finish(String id, int exitCode) {
    final i = _records.indexWhere((r) => r.id == id);
    if (i == -1) return;
    final r = _records[i];
    r.endedAt = DateTime.now();
    r.exitCode = exitCode;
    r.status = exitCode == 0
        ? SessionStatus.completed
        : (exitCode == 130 ? SessionStatus.stopped : SessionStatus.failed);
    _notify();
    _persist();
  }

  void markStopped(String id) {
    final i = _records.indexWhere((r) => r.id == id);
    if (i == -1) return;
    _records[i]
      ..status = SessionStatus.stopped
      ..endedAt = DateTime.now();
    _notify();
    _persist();
  }

  void clear() {
    _records.clear();
    _notify();
    _persist();
  }

  void _notify() => _controller.add(List.unmodifiable(_records));

  Future<File?> _file() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File(p.join(dir.path, 'sessions.json'));
    } catch (_) {
      return null;
    }
  }

  Future<void> _persist() async {
    final f = await _file();
    if (f == null) return;
    try {
      await f.writeAsString(
        jsonEncode(_records.map((r) => r.toMap()).toList()),
      );
    } catch (_) {}
  }

  Future<void> load() async {
    final f = await _file();
    if (f == null || !await f.exists()) return;
    try {
      final data = jsonDecode(await f.readAsString()) as List;
      _records
        ..clear()
        ..addAll(data.map((e) => SessionRecord.fromMap(e as Map<String, dynamic>)));
      _notify();
    } catch (_) {}
  }
}
