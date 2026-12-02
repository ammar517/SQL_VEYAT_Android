// Terminal — canlı çıktı akışı, komut geçmişi, oturum yönetimi
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/termux_service.dart';
import '../services/session_store.dart';
import '../theme.dart';
import '../widgets/termux_banner.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});
  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  static const _maxBuffer = 120000;

  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _store = SessionStore();

  final _buffer = StringBuffer();
  final _history = <String>[];
  int _histIndex = -1;

  StreamSubscription? _outSub;
  StreamSubscription? _exitSub;
  StreamSubscription? _stateSub;

  TermuxState _state = TermuxState.unknown;
  String? _activeId;
  bool _busy = false;
  bool _autoScroll = true;
  double _fontSize = 12;

  @override
  void initState() {
    super.initState();
    _state = TermuxService.state;
    _bindStreams();
    _banner();
  }

  /// Çıktı/çıkış abonelikleri. Ekran dispose olunca iptal edilir, bu yüzden
  /// yeniden görünür olduğunda (didChangeDependencies) tekrar bağlanır —
  /// aksi halde arka plandan dönen terminal sessizce ölü kalır.
  void _bindStreams() {
    _outSub ??= TermuxService.outputStream.listen(_append);
    _exitSub ??= TermuxService.exitStream.listen(_onExit);
    _stateSub ??= TermuxService.stateStream.listen((s) {
      if (mounted) setState(() => _state = s);
    });
  }

  void _banner() {
    _appendRaw(
      'SQL VEYAT Terminal v1.600.0\n'
      '──────────────────────────────────────\n'
      'Termux köprüsü üzerinden çalışır. "yardim" yazarak komutları görün.\n\n',
    );
  }

  @override
  void dispose() {
    _outSub?.cancel();
    _exitSub?.cancel();
    _stateSub?.cancel();
    _outSub = null;
    _exitSub = null;
    _stateSub = null;
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ekran yeniden aktif olduğunda (IndexedStack / geri dönüş) akışları geri bağla.
    _bindStreams();
  }

  // ── Çıktı yönetimi ────────────────────────────────────────────────

  void _append(String text) => _appendRaw(text);

  void _appendRaw(String text) {
    if (!mounted) return;
    setState(() {
      _buffer.write(text);
      if (_buffer.length > _maxBuffer) {
        final s = _buffer.toString();
        _buffer
          ..clear()
          ..write('[… kırpıldı …]\n${s.substring(s.length - _maxBuffer ~/ 2)}');
      }
    });
    if (_autoScroll) _scrollDown();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _onExit(int code) {
    final id = _activeId;
    if (id != null) _store.finish(id, code);
    _appendRaw(
      '\n[çıkış kodu: $code] ${code == 0 ? "✔ tamamlandı" : "✘ hata"}\n\n',
    );
    if (mounted) {
      setState(() {
        _activeId = null;
        _busy = false;
      });
    }
  }

  // ── Komut çalıştırma ──────────────────────────────────────────────

  Future<void> _submit() async {
    final cmd = _input.text.trim();
    if (cmd.isEmpty || _busy) return;

    _history.remove(cmd);
    _history.insert(0, cmd);
    if (_history.length > 80) _history.removeLast();
    _histIndex = -1;
    _input.clear();

    _appendRaw('\n\x1b[36m\$ $cmd\x1b[0m\n');

    if (cmd == 'temizle' || cmd == 'clear') {
      setState(() => _buffer.clear());
      return;
    }
    if (cmd == 'yardim' || cmd == 'help') {
      _appendRaw(_helpText);
      return;
    }

    if (_state != TermuxState.ready) {
      final s = await TermuxService.init();
      if (mounted) setState(() => _state = s);
      if (_state != TermuxState.ready) {
        _appendRaw('[HATA] Termux bağlantısı hazır değil.\n');
        return;
      }
    }

    final rec = _store.start(cmd);
    setState(() {
      _busy = true;
      _activeId = rec.id;
    });

    final ok = await TermuxService.run(cmd);
    if (!ok) {
      _store.finish(rec.id, -1);
      _onExit(-1);
    }
  }

  Future<void> _stop() async {
    await TermuxService.stop();
    final id = _activeId;
    if (id != null) _store.markStopped(id);
    _appendRaw('\n[!] Süreç durduruldu.\n');
    setState(() {
      _activeId = null;
      _busy = false;
    });
  }

  // ── Geçmiş gezinme ────────────────────────────────────────────────

  void _histUp() {
    if (_history.isEmpty) return;
    if (_histIndex < _history.length - 1) _histIndex++;
    _setInput(_history[_histIndex]);
  }

  void _histDown() {
    if (_histIndex <= 0) {
      _histIndex = -1;
      _input.clear();
      return;
    }
    _histIndex--;
    _setInput(_history[_histIndex]);
  }

  void _setInput(String v) {
    _input.value = TextEditingValue(
      text: v,
      selection: TextSelection.collapsed(offset: v.length),
    );
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: _buffer.toString()));
    _snack('Çıktı kopyalandı');
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _buildHeader(),
          if (_state != TermuxState.ready)
            TermuxBanner(
              state: _state,
              onChanged: (s) => setState(() => _state = s),
            ),
          Expanded(child: _buildOutput()),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: SQLVeyatTheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: SQLVeyatTheme.surfaceLight),
            ),
            child: const Icon(Icons.terminal_rounded,
                size: 17, color: SQLVeyatTheme.accent),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TERMİNAL',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                Text(
                  'Termux köprüsü · bash',
                  style: TextStyle(fontSize: 9.5, color: SQLVeyatTheme.textMuted),
                ),
              ],
            ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: SQLVeyatTheme.success),
              ),
            ),
          _iconBtn(Icons.copy_rounded, 'Kopyala', _copy),
          const SizedBox(width: 6),
          _iconBtn(Icons.delete_sweep_rounded, 'Temizle',
              () => setState(() => _buffer.clear())),
          const SizedBox(width: 6),
          _iconBtn(
            Icons.stop_rounded,
            'Durdur',
            _busy ? _stop : null,
            color: SQLVeyatTheme.error,
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, String tip, VoidCallback? onTap,
      {Color color = SQLVeyatTheme.textSecondary}) {
    return Tooltip(
      message: tip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: SQLVeyatTheme.surface,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: SQLVeyatTheme.surfaceLight),
          ),
          child: Icon(
            icon,
            size: 15,
            color: onTap == null ? SQLVeyatTheme.textMuted : color,
          ),
        ),
      ),
    );
  }

  Widget _buildOutput() {
    final text = _buffer.toString();
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF04050C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SQLVeyatTheme.surfaceLight),
        boxShadow: [
          BoxShadow(
            color: SQLVeyatTheme.accent.withOpacity(0.06),
            blurRadius: 16,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            if (text.isEmpty)
              const Center(
                child: Text(
                  'hazır',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: SQLVeyatTheme.textMuted,
                  ),
                ),
              )
            else
              SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.all(12),
                child: SelectableText(
                  _stripAnsi(text),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: _fontSize,
                    height: 1.42,
                    color: const Color(0xFFC8D3E8),
                  ),
                ),
              ),
            Positioned(
              right: 8,
              bottom: 8,
              child: GestureDetector(
                onTap: () {
                  setState(() => _autoScroll = !_autoScroll);
                  if (_autoScroll) _scrollDown();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: SQLVeyatTheme.surface.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: SQLVeyatTheme.surfaceLight),
                  ),
                  child: Icon(
                    _autoScroll
                        ? Icons.vertical_align_bottom_rounded
                        : Icons.pan_tool_rounded,
                    size: 13,
                    color: _autoScroll
                        ? SQLVeyatTheme.accent
                        : SQLVeyatTheme.textMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: SQLVeyatTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _busy
              ? SQLVeyatTheme.success.withOpacity(0.4)
              : SQLVeyatTheme.surfaceLight,
        ),
      ),
      child: Row(
        children: [
          const Text(
            '\$',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: SQLVeyatTheme.accent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _input,
              focusNode: _focus,
              enabled: !_busy,
              onSubmitted: (_) => _submit(),
              textInputAction: TextInputAction.send,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: _fontSize + 1,
                color: SQLVeyatTheme.textPrimary,
              ),
              cursorColor: SQLVeyatTheme.accent,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                hintText: _busy ? 'çalışıyor…' : 'komut girin',
                hintStyle: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: SQLVeyatTheme.textMuted,
                ),
              ),
            ),
          ),
          _iconBtn(Icons.keyboard_arrow_up_rounded, 'Geçmiş', _histUp),
          const SizedBox(width: 4),
          _iconBtn(Icons.keyboard_arrow_down_rounded, 'İleri', _histDown),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: _busy ? _stop : _submit,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: LinearGradient(
                  colors: _busy
                      ? [SQLVeyatTheme.error, const Color(0xFFB03030)]
                      : [SQLVeyatTheme.accent, SQLVeyatTheme.accentDim],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_busy ? SQLVeyatTheme.error : SQLVeyatTheme.accent)
                        .withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _busy ? Icons.stop_rounded : Icons.arrow_upward_rounded,
                size: 19,
                color: SQLVeyatTheme.voidColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _stripAnsi(String s) =>
      s.replaceAll(RegExp(r'\x1b\[[0-9;]*[A-Za-z]'), '');

  static const _helpText = '''
KOMUTLAR
  yardim / help     bu listeyi göster
  temizle / clear   ekranı temizle

KISAYOLLAR
  sql               SQL_VEYAT ana menüsünü başlat
  kabuk             yeni bash oturumu
  kur               SQL_VEYAT deposunu klonla + pip kur
  git pull          güncelleme çek

NOTLAR
  · Uzun işlemler arka planda sürer, panelde görünür.
  · Komutlar ~/SQL_VEYAT dizininde çalışır.
  · Çıktı 120 KB'de kırpılır.
''';
}
