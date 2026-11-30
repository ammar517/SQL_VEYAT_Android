# Task Manager — Görev yönetimi
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class Task {
  final String id;
  final String name;
  final String command;
  final DateTime startTime;
  DateTime? endTime;
  TaskStatus status;
  String output;
  int exitCode;

  Task({
    required this.id,
    required this.name,
    required this.command,
    required this.startTime,
    this.status = TaskStatus.running,
    this.output = '',
    this.exitCode = 0,
  });

  Duration get duration =>
      (endTime ?? DateTime.now()).difference(startTime);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'command': command,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime?.toIso8601String(),
        'status': status.name,
        'output': output,
        'exitCode': exitCode,
      };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
        id: map['id'],
        name: map['name'],
        command: map['command'],
        startTime: DateTime.parse(map['startTime']),
        endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
        status: TaskStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => TaskStatus.running,
        ),
        output: map['output'] ?? '',
        exitCode: map['exitCode'] ?? 0,
      );
}

enum TaskStatus { running, completed, failed, stopped }

class TaskManager {
  static final _instance = TaskManager._();
  factory TaskManager() => _instance;
  TaskManager._();

  final List<Task> _tasks = [];
  final _controller = StreamController<List<Task>>.broadcast();
  Stream<List<Task>> get tasksStream => _controller.stream;
  List<Task> get tasks => List.unmodifiable(_tasks);

  /// Yeni görev oluştur
  Task createTask({required String name, required String command}) {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      command: command,
      startTime: DateTime.now(),
    );
    _tasks.insert(0, task);
    _notify();
    _save();
    return task;
  }

  /// Görevi güncelle
  void updateTask(String id, {TaskStatus? status, String? output, int? exitCode, DateTime? endTime}) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final task = _tasks[idx];
    if (status != null) task.status = status;
    if (output != null) task.output = output;
    if (exitCode != null) task.exitCode = exitCode;
    if (endTime != null) task.endTime = endTime;
    _notify();
    _save();
  }

  /// Görevi durdur
  void stopTask(String id) {
    updateTask(id, status: TaskStatus.stopped, endTime: DateTime.now());
  }

  /// Görevi sil
  void removeTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _notify();
    _save();
  }

  /// Tüm görevleri temizle
  void clearAll() {
    _tasks.clear();
    _notify();
    _save();
  }

  /// İstatistikler
  Map<String, int> get stats {
    return {
      'total': _tasks.length,
      'running': _tasks.where((t) => t.status == TaskStatus.running).length,
      'completed': _tasks.where((t) => t.status == TaskStatus.completed).length,
      'failed': _tasks.where((t) => t.status == TaskStatus.failed).length,
      'stopped': _tasks.where((t) => t.status == TaskStatus.stopped).length,
    };
  }

  void _notify() => _controller.add(List.unmodifiable(_tasks));

  Future<void> _save() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'tasks.json'));
      await file.writeAsString(jsonEncode(_tasks.map((t) => t.toMap()).toList()));
    } catch (_) {}
  }

  Future<void> load() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'tasks.json'));
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString());
        _tasks.clear();
        for (final item in data) {
          _tasks.add(Task.fromMap(item));
        }
        _notify();
      }
    } catch (_) {}
  }

  static void dispose() => _instance._controller.close();
}
