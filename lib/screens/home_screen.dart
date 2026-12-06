// Panel — sistem durumu, arka plan süreçleri, hızlı işlemler
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../main.dart';
import '../services/termux_service.dart';
import '../services/session_store.dart';
import '../theme.dart';
import '../widgets/termux_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = SessionStore();
  StreamSubscription? _stateSub;
  StreamSubscription? _sessionSub;
  Timer? _tick;
  TermuxState _state = TermuxState.unknown;

  @override
  void initState() {
    super.initState();
    _state = TermuxService.state;
    _stateSub = TermuxService.stateStream.listen((s) {
      if (mounted) setState(() => _state = s);
    });
    _sessionSub = _store.stream.listen((_) {
      if (mounted) setState(() {});
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _sessionSub?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _store.records
        .where((r) => r.status == SessionStatus.running)
        .toList();
    final recent = _store.records.take(4).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
        children: [
          _buildBrand(),
          if (_state != TermuxState.ready)
            TermuxBanner(state: _state, onChanged: (s) {
              if (mounted) setState(() => _state = s);
            }),
          _buildStatusStrip(running.length),
          const SectionLabel('HIZLI İŞLEM'),
          _buildQuickActions(),
          SectionLabel(
            'ARKA PLAN SÜREÇLERİ',
            trailing: running.isEmpty
                ? null
                : VeyatBadge('${running.length} AKTİF', color: SQLVeyatTheme.success),
          ),
          if (running.isEmpty)
            _buildEmptyRunning()
          else
            ...running.map((r) => _buildRunningCard(r)),
          const SectionLabel('SON OTURUMLAR'),
          if (recent.isEmpty)
            _buildEmptyRecent()
          else
            ...recent.map((r) => _buildRecentRow(r)),
          const SizedBox(height: 8),
          _buildLegalNote(),
        ],
      ),
    );
  }

  Widget _buildBrand() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [SQLVeyatTheme.accent, SQLVeyatTheme.violet],
              ),
              boxShadow: [
                BoxShadow(
                  color: SQLVeyatTheme.accent.withOpacity(0.4),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.storage_rounded,
                color: SQLVeyatTheme.voidColor, size: 23),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SQL VEYAT',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                Text(
                  'GÜVENLİK ARAŞTIRMA TERMİNALİ',
                  style: TextStyle(
                    fontSize: 8.5,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                    color: SQLVeyatTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const VeyatBadge('v1.600.0'),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildStatusStrip(int runningCount) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StatusDot(
            online: _state == TermuxState.ready,
            label: 'TERMUX',
          ),
          StatusDot(
            online: runningCount > 0,
            label: 'SÜREÇ',
            neutral: runningCount == 0,
          ),
          StatusDot(
            online: _state == TermuxState.ready,
            label: 'KÖPRÜ',
            neutral: _state != TermuxState.ready,
          ),
          StatusDot(
            online: true,
            label: 'OTURUM',
            neutral: _store.records.isEmpty,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 80.ms, duration: 300.ms);
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _action(
              icon: Icons.play_arrow_rounded,
              label: 'SQL_VEYAT',
              sub: 'Ana menüyü başlat',
              color: SQLVeyatTheme.success,
              onTap: () => _launch('bash SQL_VEYAT', 'SQL_VEYAT ana menü'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _action(
              icon: Icons.terminal_rounded,
              label: 'Kabuk',
              sub: 'Etkileşimli bash',
              color: SQLVeyatTheme.accent,
              onTap: () => _launch('bash', 'Kabuk', interactive: true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _action(
              icon: Icons.download_rounded,
              label: 'Kur',
              sub: 'Depoyu hazırla',
              color: SQLVeyatTheme.violet,
              onTap: _provision,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 140.ms, duration: 300.ms);
  }

  Widget _action({
    required IconData icon,
    required String label,
    required String sub,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      margin: EdgeInsets.zero,
      glow: color,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 7),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: SQLVeyatTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 9, color: SQLVeyatTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRunning() {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.pause_circle_outline_rounded,
              size: 34, color: SQLVeyatTheme.textMuted.withOpacity(0.6)),
          const SizedBox(height: 10),
          const Text(
            'Arka planda çalışan süreç yok',
            style: TextStyle(fontSize: 12.5, color: SQLVeyatTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Terminalden başlattığınız uzun işlemler burada canlı görünür.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: SQLVeyatTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildRunningCard(SessionRecord r) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      glow: SQLVeyatTheme.success,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Pulse(),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  r.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                _fmt(r.duration),
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: SQLVeyatTheme.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            r.command,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontFamily: 'monospace',
              color: SQLVeyatTheme.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openTerminal(),
                  icon: const Icon(Icons.open_in_full_rounded, size: 14),
                  label: const Text('İZLE'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SQLVeyatTheme.accent,
                    side: const BorderSide(color: SQLVeyatTheme.surfaceHigh),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _stop(r),
                icon: const Icon(Icons.stop_rounded, size: 14),
                label: const Text('DURDUR'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SQLVeyatTheme.error,
                  side: BorderSide(
                      color: SQLVeyatTheme.error.withOpacity(0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  textStyle:
                      const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRecent() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, 6),
      child: Text(
        'Henüz oturum yok.',
        style: TextStyle(fontSize: 11.5, color: SQLVeyatTheme.textMuted),
      ),
    );
  }

  Widget _buildRecentRow(SessionRecord r) {
    final color = switch (r.status) {
      SessionStatus.completed => SQLVeyatTheme.success,
      SessionStatus.failed => SQLVeyatTheme.error,
      SessionStatus.stopped => SQLVeyatTheme.warning,
      SessionStatus.running => SQLVeyatTheme.accent,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 5, 20, 5),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              r.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: SQLVeyatTheme.textSecondary,
              ),
            ),
          ),
          Text(
            '${r.exitCode}',
            style: TextStyle(
              fontSize: 10,
              fontFamily: 'monospace',
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _fmt(r.duration),
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'monospace',
              color: SQLVeyatTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalNote() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Text(
        'Eğitim ve yetkili test amaçlıdır. Hedef sistemlerde yapılan tüm işlemler '
        'kullanıcının sorumluluğundadır.',
        style: TextStyle(
          fontSize: 10,
          height: 1.5,
          color: SQLVeyatTheme.textMuted.withOpacity(0.85),
        ),
      ),
    );
  }

  // ── İşlemler ───────────────────────────────────────────────────────

  Future<void> _launch(String command, String title,
      {bool interactive = false}) async {
    if (_state != TermuxState.ready) {
      await TermuxService.init().then((s) {
        if (mounted) setState(() => _state = s);
      });
      if (_state != TermuxState.ready) {
        _snack(_hazirDegilMesaj());
        return;
      }
    }
    final rec = _store.start(command, title: title);
    final ok = await TermuxService.run(command, interactive: interactive);
    if (!ok) {
      _store.finish(rec.id, -1);
      _snack('Komut başlatılamadı.');
    }
    _openTerminal();
  }

  String _hazirDegilMesaj() {
    switch (_state) {
      case TermuxState.noPermission:
        return 'Termux izni yok — banner\'dan izin ver.';
      case TermuxState.noStorage:
        return 'Depolama izni yok — banner\'dan izin ver.';
      case TermuxState.notInstalled:
        return 'Termux kurulu değil.';
      default:
        return 'Önce Termux bağlantısını kurun.';
    }
  }

  Future<void> _provision() async {
    if (_state != TermuxState.ready) {
      await TermuxService.init().then((s) {
        if (mounted) setState(() => _state = s);
      });
      if (_state != TermuxState.ready) {
        _snack(_hazirDegilMesaj());
        return;
      }
    }
    final rec = _store.start('provision', title: 'Depo hazırlığı');
    final msg = await TermuxService.provision();
    _store.finish(rec.id, 0);
    _snack(msg);
    _openTerminal();
  }

  Future<void> _stop(SessionRecord r) async {
    await TermuxService.stop();
    _store.markStopped(r.id);
    if (mounted) setState(() {});
  }

  void _openTerminal() {
    final shell = context.findAncestorStateOfType<MainShellProxy>();
    shell?.goTo(2);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
  }
}

/// MainShell'e sekme değiştirme erişimi.
abstract class MainShellProxy extends State<MainShell> {
  void goTo(int index);
}

class _Pulse extends StatefulWidget {
  const _Pulse();
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: SQLVeyatTheme.success,
          boxShadow: [
            BoxShadow(
              color: SQLVeyatTheme.success
                  .withOpacity(0.3 + 0.5 * _c.value),
              blurRadius: 4 + 8 * _c.value,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}
