// Ayarlar — terminal tercihleri, Termux bağlantısı, hakkında
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/termux_service.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _kFont = 'term_font';
  static const _kAutoScroll = 'term_autoscroll';
  static const _kConfirm = 'confirm_danger';

  double _font = 12;
  bool _autoScroll = true;
  bool _confirm = true;
  TermuxState _state = TermuxState.unknown;
  StreamSubscription? _stateSub;

  @override
  void initState() {
    super.initState();
    _state = TermuxService.state;
    _stateSub = TermuxService.stateStream.listen((s) {
      if (mounted) setState(() => _state = s);
    });
    _load();
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _font = p.getDouble(_kFont) ?? 12;
      _autoScroll = p.getBool(_kAutoScroll) ?? true;
      _confirm = p.getBool(_kConfirm) ?? true;
    });
  }

  Future<void> _save(String k, Object v) async {
    final p = await SharedPreferences.getInstance();
    if (v is double) await p.setDouble(k, v);
    if (v is bool) await p.setBool(k, v);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 120),
        children: [
          const ScreenHeader(
            title: 'Ayarlar',
            subtitle: 'Terminal ve bağlantı tercihleri',
          ),
          const SectionLabel('TERMUX BAĞLANTISI'),
          _buildConnection(),
          const SectionLabel('TERMİNAL'),
          _buildSlider(),
          _buildSwitch(
            icon: Icons.vertical_align_bottom_rounded,
            title: 'Otomatik kaydırma',
            sub: 'Yeni çıktıda aşağı kaydır',
            value: _autoScroll,
            onChange: (v) {
              setState(() => _autoScroll = v);
              _save(_kAutoScroll, v);
            },
          ),
          _buildSwitch(
            icon: Icons.warning_amber_rounded,
            title: 'İşlem onayı',
            sub: 'Uzun süren komutlarda onay iste',
            value: _confirm,
            onChange: (v) {
              setState(() => _confirm = v);
              _save(_kConfirm, v);
            },
          ),
          const SectionLabel('BAKIM'),
          _buildAction(
            icon: Icons.cleaning_services_rounded,
            title: 'Geçici dosyaları temizle',
            sub: 'Termux betik kalıntıları',
            color: SQLVeyatTheme.warning,
            onTap: _cleanTemp,
          ),
          _buildAction(
            icon: Icons.refresh_rounded,
            title: 'Bağlantıyı yeniden kur',
            sub: 'Termux durumunu tekrar kontrol et',
            color: SQLVeyatTheme.accent,
            onTap: () async {
              final s = await TermuxService.init();
              if (mounted) setState(() => _state = s);
              _snack('Durum: ${_label(s)}');
            },
          ),
          const SectionLabel('HAKKINDA'),
          _buildAbout(),
          const SizedBox(height: 10),
          _buildLegal(),
        ],
      ),
    );
  }

  Widget _buildConnection() {
    final (color, text) = switch (_state) {
      TermuxState.ready => (SQLVeyatTheme.success, 'Bağlı'),
      TermuxState.noPermission => (SQLVeyatTheme.warning, 'İzin gerekli'),
      TermuxState.notInstalled => (SQLVeyatTheme.error, 'Termux yok'),
      _ => (SQLVeyatTheme.textMuted, 'Bilinmiyor'),
    };
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      glow: color,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cable_rounded, size: 18, color: color),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Köprü durumu',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
              ),
              VeyatBadge(text, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => TermuxService.openPermissionSettings(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    side: const BorderSide(color: SQLVeyatTheme.surfaceHigh),
                    textStyle: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('İZİN AYARLARI'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => TermuxService.openTermux(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    side: const BorderSide(color: SQLVeyatTheme.surfaceHigh),
                    textStyle: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('TERMUX AÇ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlider() {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.text_fields_rounded,
                  size: 17, color: SQLVeyatTheme.textSecondary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Yazı boyutu',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                '${_font.toInt()}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: SQLVeyatTheme.accent,
                ),
              ),
            ],
          ),
          Slider(
            value: _font,
            min: 9,
            max: 20,
            divisions: 11,
            activeColor: SQLVeyatTheme.accent,
            inactiveColor: SQLVeyatTheme.surfaceHigh,
            onChanged: (v) {
              setState(() => _font = v);
              _save(_kFont, v);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch({
    required IconData icon,
    required String title,
    required String sub,
    required bool value,
    required ValueChanged<bool> onChange,
  }) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 17, color: SQLVeyatTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(
                      fontSize: 10.5, color: SQLVeyatTheme.textMuted),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChange,
            activeColor: SQLVeyatTheme.accent,
            activeTrackColor: SQLVeyatTheme.accent.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildAction({
    required IconData icon,
    required String title,
    required String sub,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      glow: color,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(
                      fontSize: 10.5, color: SQLVeyatTheme.textMuted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              size: 18, color: SQLVeyatTheme.textMuted),
        ],
      ),
    );
  }

  Widget _buildAbout() {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [SQLVeyatTheme.accent, SQLVeyatTheme.violet],
                  ),
                ),
                child: const Icon(Icons.storage_rounded,
                    color: SQLVeyatTheme.voidColor, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SQL VEYAT',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: SQLVeyatTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Android · v1.600.0',
                    style: TextStyle(
                        fontSize: 11, color: SQLVeyatTheme.textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Güvenlik araştırma terminali. Python çekirdeği Termux içinde çalışır, '
            'uygulama yalnızca köprü ve arayüz sağlar.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.55,
              color: SQLVeyatTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: const [
              VeyatBadge('AÇIK KAYNAK'),
              VeyatBadge('TERMUX'),
              VeyatBadge('FLUTTER'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegal() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: SQLVeyatTheme.warning.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: SQLVeyatTheme.warning.withOpacity(0.25)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.gavel_rounded,
                size: 15, color: SQLVeyatTheme.warning),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Eğitim ve yetkili test amaçlıdır. Hedef sistemlerde yapılan tüm '
                'işlemler kullanıcının sorumluluğundadır. Yalnızca yetkiniz olan '
                'sistemlerde kullanın.',
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.55,
                  color: SQLVeyatTheme.warning.withOpacity(0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _label(TermuxState s) => switch (s) {
        TermuxState.ready => 'bağlı',
        TermuxState.noPermission => 'izin gerekli',
        TermuxState.notInstalled => 'Termux yok',
        _ => 'bilinmiyor',
      };

  Future<void> _cleanTemp() async {
    _snack('Temizlik başlatıldı');
    if (TermuxService.state != TermuxState.ready) return;
    await TermuxService.run(
      'rm -rf ~/SQL_VEYAT/__pycache__ 2>/dev/null; '
      'find ~/SQL_VEYAT -name "*.pyc" -delete 2>/dev/null; '
      'echo "gecici dosyalar temizlendi"',
    );
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }
}
