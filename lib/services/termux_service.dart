// Terminal Motoru — Termux RUN_COMMAND köprüsü
//
// Mimari:
//   Flutter  →  MethodChannel  →  MainActivity  →  Termux RUN_COMMAND intent
//   Termux   →  stdout dosyası  →  MainActivity poll  →  EventChannel  →  Flutter
//
// Termux'un RUN_COMMAND intent'i çıktıyı bize vermez; bu yüzden her komut
// Termux'ta bir betik olarak çalıştırılır ve stdout/stderr doğrudan
// uygulamanın özel dizinindeki bir dosyaya yazılır. MainActivity bu dosyayı
// poll edip EventChannel üzerinden Flutter'a akıtır.
import 'dart:async';
import 'package:flutter/services.dart';

enum TermuxState { unknown, notInstalled, noPermission, noStorage, ready }

class TerminalSession {
  final String id;
  final String command;
  final DateTime startedAt;
  final bool background;

  const TerminalSession({
    required this.id,
    required this.command,
    required this.startedAt,
    this.background = false,
  });
}

class TermuxService {
  static const _method = MethodChannel('com.sqlveyat.app/termux');
  static const _events = EventChannel('com.sqlveyat.app/termux/output');

  static final _outputController = StreamController<String>.broadcast();
  static final _exitController = StreamController<int>.broadcast();
  static final _stateController = StreamController<TermuxState>.broadcast();

  static TermuxState _state = TermuxState.unknown;
  static String? _activeSessionId;
  static StreamSubscription? _eventSub;

  static Stream<String> get outputStream => _outputController.stream;
  static Stream<int> get exitStream => _exitController.stream;
  static Stream<TermuxState> get stateStream => _stateController.stream;

  static TermuxState get state => _state;
  static bool get isReady => _state == TermuxState.ready;
  static String? get activeSessionId => _activeSessionId;

  /// Ortamı hazırla: Termux kurulu mu, izin var mı, bootstrap tamam mı.
  static Future<TermuxState> init() async {
    _bindEvents();
    try {
      final raw = await _method.invokeMethod<String>('checkEnvironment');
      _setState(_parse(raw));
    } on PlatformException {
      _setState(TermuxState.notInstalled);
    }
    return _state;
  }

  static TermuxState _parse(String? raw) {
    switch (raw) {
      case 'ready':
        return TermuxState.ready;
      case 'no_permission':
        return TermuxState.noPermission;
      case 'no_storage':
        return TermuxState.noStorage;
      default:
        return TermuxState.notInstalled;
    }
  }

  static void _setState(TermuxState s) {
    if (_state == s) return;
    _state = s;
    _stateController.add(s);
  }

  static void _bindEvents() {
    _eventSub ??= _events.receiveBroadcastStream().listen((event) {
      if (event is! Map) return;
      final type = event['type'];
      if (type == 'output') {
        final data = event['data'];
        if (data is String && data.isNotEmpty) _outputController.add(data);
      } else if (type == 'exit') {
        final code = event['code'];
        _activeSessionId = null;
        _exitController.add(code is int ? code : -1);
      }
    });
  }

  /// Termux izin ekranını aç.
  static Future<void> openPermissionSettings() async {
    try {
      await _method.invokeMethod('openTermuxPermission');
    } on PlatformException {
      /* yoksay */
    }
  }

  /// Termux'u aç (kurulum yönlendirmesi için).
  static Future<void> openTermux() async {
    try {
      await _method.invokeMethod('openTermux');
    } on PlatformException {
      /* yoksay */
    }
  }

  /// Ortak çıktı klasörü için depolama izni iste (Android 11+).
  static Future<void> requestStoragePermission() async {
    try {
      await _method.invokeMethod('requestStoragePermission');
    } on PlatformException {
      /* yoksay */
    }
  }

  /// SQL_VEYAT deposunu hazırla (klon + pip).
  static Future<String> provision() async {
    if (!isReady) return 'Termux hazır değil.';
    try {
      final out = await _method.invokeMethod<String>('provision');
      return out ?? '';
    } on PlatformException catch (e) {
      return 'HATA: ${e.message}';
    }
  }

  /// Komut çalıştır.
  /// [background] true ise oturum uygulama kapansa da Termux'ta sürer.
  /// [interactive] true ise etkileşimli kabuk: çıktı yakalanmaz, Termux
  /// terminal oturumu açılır (kullanıcı yazabilir).
  static Future<bool> run(
    String command, {
    bool background = false,
    bool interactive = false,
  }) async {
    if (!isReady) {
      _outputController.add(
        '[HATA] Termux hazır değil (durum: ${_state.name}).\n',
      );
      return false;
    }
    try {
      final id = await _method.invokeMethod<String>('run', {
        'command': command,
        'background': background,
        'interactive': interactive,
      });
      _activeSessionId = id;
      return id != null;
    } on PlatformException catch (e) {
      _outputController.add('[HATA] Komut başlatılamadı: ${e.message}\n');
      return false;
    }
  }

  /// Çalışan komutu durdur.
  static Future<void> stop() async {
    try {
      await _method.invokeMethod('stop');
    } on PlatformException {
      /* yoksay */
    }
    _activeSessionId = null;
  }

  /// Arka plan süreci sürüyor mu?
  static Future<bool> isRunning() async {
    try {
      final r = await _method.invokeMethod<bool>('isRunning');
      return r ?? false;
    } on PlatformException {
      return false;
    }
  }

  static void addLocal(String text) => _outputController.add(text);

  static void dispose() {
    _eventSub?.cancel();
    _eventSub = null;
  }
}
