# Terminal Manager — Termux:Boot entegrasyonu
import 'dart:async';
import 'package:flutter/services.dart';

class TermuxService {
  static const _channel = MethodChannel('com.sqlveyat.app/termux');
  static final _outputController = StreamController<String>.broadcast();
  static final _statusController = StreamController<bool>.broadcast();

  static bool _isRunning = false;
  static bool _termuxInstalled = false;

  // Stream'ler — UI'dan dinlenir
  static Stream<String> get outputStream => _outputController.stream;
  static Stream<bool> get statusStream => _statusController.stream;

  static bool get isRunning => _isRunning;
  static bool get termuxInstalled => _termuxInstalled;

  /// Termux:Boot servisini başlat
  static Future<bool> start() async {
    try {
      final result = await _channel.invokeMethod<bool>('startTermuxBoot');
      _isRunning = result ?? false;
      _statusController.add(_isRunning);
      if (_isRunning) {
        _termuxInstalled = true;
        _outputController.add('[SQL VEYAT] Termux:Boot başlatıldı.\n');
        _outputController.add('[SQL VEYAT] SQL_VEYAT_5.6.7 çalıştırılıyor...\n');
        _pollStatus();
      }
      return _isRunning;
    } on PlatformException catch (e) {
      _outputController.add('[HATA] Termux:Boot başlatılamadı: ${e.message}\n');
      _outputController.add('[İPUCU] Termux + Termux:Boot uygulamalarını kurduğunuzdan emin olun.\n');
      return false;
    }
  }

  /// Termux:Boot servisini durdur
  static Future<bool> stop() async {
    try {
      await _channel.invokeMethod('stopTermuxBoot');
      _isRunning = false;
      _statusController.add(false);
      _outputController.add('[SQL VEYAT] Termux:Boot durduruldu.\n');
      return true;
    } on PlatformException {
      _isRunning = false;
      _statusController.add(false);
      return false;
    }
  }

  /// Komut çalıştır (doğrudan)
  static Future<String> runCommand(String command) async {
    try {
      final result = await _channel.invokeMethod<String>('runCommand', {'command': command});
      _outputController.add('$ $command\n');
      _outputController.add('$result\n');
      return result ?? '';
    } on PlatformException catch (e) {
      final err = '[HATA] ${e.message}\n';
      _outputController.add(err);
      return err;
    }
  }

  /// Durum sorgula
  static Future<bool> isRunning() async {
    try {
      final result = await _channel.invokeMethod<bool>('isTermuxRunning');
      _isRunning = result ?? false;
      return _isRunning;
    } on PlatformException {
      return false;
    }
  }

  /// Arka planda durum polling
  static void _pollStatus() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (!_isRunning) return false;
      try {
        final running = await isRunning();
        if (!running) {
          _outputController.add('[SQL VEYAT] Süreç tamamlandı.\n');
        }
        return running;
      } catch (_) {
        return false;
      }
    });
  }

  /// Çıktı ekle (UI'dan)
  static void addOutput(String text) {
    _outputController.add(text);
  }

  /// Terminali temizle
  static void clear() {
    _outputController.add('\x1b[2J\x1b[H');
  }

  static void dispose() {
    _outputController.close();
    _statusController.close();
  }
}
