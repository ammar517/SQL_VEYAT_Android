// Projeler — oturum geçmişi, durum ve süre kaydı
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/session_store.dart';
import '../theme.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _store = SessionStore();
  StreamSubscription? _sub;
  String _filter = 'hepsi';

  @override
  void initState() {
    super.initState();
    _sub = _store.stream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = _store.records;
    final list = switch (_filter) {
      'aktif' => all.where((r) => r.status == SessionStatus.running).toList(),
      'hata' => all.where((r) => r.status == SessionStatus.failed).toList(),
      'bitti' => all
          .where((r) =>
              r.status == SessionStatus.completed ||
              r.status == SessionStatus.stopped)
          .toList(),
      _ => all,
    };

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 120),
        children: [
          ScreenHeader(
            title: 'Oturumlar',
            subtitle: '${all.length} kayıt',
            actions: [
              if (all.isNotEmpty)
                IconButton(
                  onPressed: _confirmClear,
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 20, color: SQLVeyatTheme.textSecondary),
                  tooltip: 'Geçmişi temizle',
                ),
            ],
          ),
          _buildStats(all),
          _buildFilters(),
          if (list.isEmpty)
            _buildEmpty()
          else
            ...list.map(_buildRow),
        ],
      ),
    );
  }

  Widget _buildStats(List<SessionRecord> all) {
    int c(SessionStatus s) => all.where((r) => r.status == s).length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _stat('AKTİF', c(SessionStatus.running), SQLVeyatTheme.success),
          const SizedBox(width: 8),
          _stat('BİTTİ', c(SessionStatus.completed), SQLVeyatTheme.accent),
          const SizedBox(width: 8),
          _stat('HATA', c(SessionStatus.failed), SQLVeyatTheme.error),
          const SizedBox(width: 8),
          _stat('DURDU', c(SessionStatus.stopped), SQLVeyatTheme.warning),
        ],
      ),
    );
  }

  Widget _stat(String label, int value, Color color) {
    return Expanded(
      child: GlassCard(
        margin: EdgeInsets.zero,
        glow: color,
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: const TextStyle(
                fontSize: 8,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
                color: SQLVeyatTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const opts = [
      ('hepsi', 'HEPSİ'),
      ('aktif', 'AKTİF'),
      ('bitti', 'BİTTİ'),
      ('hata', 'HATA'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: opts.map((o) {
          final sel = _filter == o.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 7),
            child: GestureDetector(
              onTap: () => setState(() => _filter = o.$1),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: sel
                      ? SQLVeyatTheme.accent.withOpacity(0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: sel
                        ? SQLVeyatTheme.accent.withOpacity(0.4)
                        : SQLVeyatTheme.surfaceLight,
                  ),
                ),
                child: Text(
                  o.$2,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: sel
                        ? SQLVeyatTheme.accent
                        : SQLVeyatTheme.textMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 0),
      child: Column(
        children: [
          Icon(Icons.history_rounded,
              size: 44, color: SQLVeyatTheme.textMuted.withOpacity(0.5)),
          const SizedBox(height: 12),
          const Text(
            'Kayıt yok',
            style: TextStyle(fontSize: 13, color: SQLVeyatTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Terminalde çalıştırdığınız her komut burada saklanır.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: SQLVeyatTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(SessionRecord r) {
    final (color, label) = switch (r.status) {
      SessionStatus.running => (SQLVeyatTheme.success, 'ÇALIŞIYOR'),
      SessionStatus.completed => (SQLVeyatTheme.accent, 'TAMAM'),
      SessionStatus.failed => (SQLVeyatTheme.error, 'HATA'),
      SessionStatus.stopped => (SQLVeyatTheme.warning, 'DURDURULDU'),
    };

    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      glow: color,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  r.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
              ),
              VeyatBadge(label, color: color),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            r.command,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              height: 1.4,
              color: SQLVeyatTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _meta(Icons.schedule_rounded, _time(r.startedAt)),
              const SizedBox(width: 14),
              _meta(Icons.timer_outlined, _dur(r.duration)),
              const Spacer(),
              Text(
                'çıkış ${r.exitCode}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9.5,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 11, color: SQLVeyatTheme.textMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 9.5,
            color: SQLVeyatTheme.textMuted,
          ),
        ),
      ],
    );
  }

  String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  String _dur(Duration d) {
    if (d.inMinutes > 0) return '${d.inMinutes}dk ${d.inSeconds % 60}sn';
    return '${d.inSeconds}sn';
  }

  void _confirmClear() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Geçmişi temizle'),
        content: const Text('Tüm oturum kayıtları silinecek. Devam?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İPTAL'),
          ),
          ElevatedButton(
            onPressed: () {
              _store.clear();
              Navigator.pop(ctx);
            },
            child: const Text('SİL'),
          ),
        ],
      ),
    );
  }
}
