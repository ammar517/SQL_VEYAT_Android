// Termux bağlantı bandı — kurulum / izin yönlendirmesi
import 'package:flutter/material.dart';
import '../services/termux_service.dart';
import '../theme.dart';

class TermuxBanner extends StatefulWidget {
  final TermuxState state;
  final ValueChanged<TermuxState> onChanged;

  const TermuxBanner({super.key, required this.state, required this.onChanged});

  @override
  State<TermuxBanner> createState() => _TermuxBannerState();
}

class _TermuxBannerState extends State<TermuxBanner> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final (color, icon, title, body, action, actionLabel) = switch (widget.state) {
      TermuxState.notInstalled => (
          SQLVeyatTheme.error,
          Icons.download_rounded,
          'Termux kurulu değil',
          'Terminal köprüsü için Termux ve Termux:Boot gerekir.',
          _openTermux,
          'TERMUX KUR',
        ),
      TermuxState.noPermission => (
          SQLVeyatTheme.warning,
          Icons.lock_open_rounded,
          'RUN_COMMAND izni yok',
          'Termux\'ta: echo "allow-external-apps=true" >> ~/.termux/termux.properties '
              'yazıp Termux\'u yeniden açın, sonra İZİN VER\'e dokunun.',
          _openPermission,
          'İZİN VER',
        ),
      TermuxState.noStorage => (
          SQLVeyatTheme.warning,
          Icons.folder_shared_rounded,
          'Depolama izni yok',
          'Çıktı klasörü için "Tüm dosyalara erişim" iznini verin.',
          _openStorage,
          'İZİN VER',
        ),
      _ => (
          SQLVeyatTheme.accent,
          Icons.check_circle_outline_rounded,
          'Termux hazır',
          'Köprü kuruldu.',
          _recheck,
          'YENİDEN KONTROL',
        ),
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 11,
              height: 1.45,
              color: SQLVeyatTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _busy ? null : action,
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color.withOpacity(0.5)),
                padding: const EdgeInsets.symmetric(vertical: 9),
                textStyle:
                    const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800),
              ),
              child: _busy
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: color),
                    )
                  : Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openTermux() async {
    await TermuxService.openTermux();
    await Future.delayed(const Duration(seconds: 2));
    await _recheck();
  }

  Future<void> _openPermission() async {
    await TermuxService.openPermissionSettings();
    await Future.delayed(const Duration(seconds: 2));
    await _recheck();
  }

  Future<void> _openStorage() async {
    await TermuxService.requestStoragePermission();
    await Future.delayed(const Duration(seconds: 2));
    await _recheck();
  }

  Future<void> _recheck() async {
    setState(() => _busy = true);
    final s = await TermuxService.init();
    if (mounted) {
      setState(() => _busy = false);
      widget.onChanged(s);
    }
  }
}
