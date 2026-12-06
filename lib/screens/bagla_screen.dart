// Bağla — APK ↔ terminal yerel eşleşme
//
// Terminalde "Bağla" menüsü 6 haneli kod gösterir; buraya girilir. Eşleşince
// SQL_VEYAT oturumu başlatılır. İnternet gerekmez (aynı cihaz).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/termux_service.dart';
import '../theme.dart';

class BaglaScreen extends StatefulWidget {
  const BaglaScreen({super.key});
  @override
  State<BaglaScreen> createState() => _BaglaScreenState();
}

class _BaglaScreenState extends State<BaglaScreen> {
  final _ctrl = TextEditingController();
  String? _mesaj;
  bool _ok = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _bagla() async {
    final kod = _ctrl.text.trim();
    if (kod.length != 6) {
      setState(() {
        _ok = false;
        _mesaj = 'Kod 6 haneli olmalı';
      });
      return;
    }
    if (!TermuxService.isReady) {
      setState(() {
        _ok = false;
        _mesaj = 'Termux hazır değil — Panel sekmesinden bağlan';
      });
      return;
    }
    final ok = await TermuxService.run('SQL_VEYAT --bagla $kod');
    setState(() {
      _ok = ok;
      _mesaj = ok ? 'Bağlantı başlatıldı — Terminal sekmesi' : 'Başlatılamadı';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
        children: [
          const Text('BAĞLA',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: SQLVeyatTheme.textPrimary)),
          const SizedBox(height: 6),
          const Text('Terminaldeki 6 haneli kodu gir',
              style: TextStyle(color: SQLVeyatTheme.textSecondary)),
          const SizedBox(height: 28),
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 30,
                letterSpacing: 12,
                fontWeight: FontWeight.w700,
                color: SQLVeyatTheme.textPrimary),
            decoration: InputDecoration(
              hintText: '000000',
              hintStyle: TextStyle(
                  color: SQLVeyatTheme.textMuted, letterSpacing: 12),
              filled: true,
              fillColor: SQLVeyatTheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: SQLVeyatTheme.surfaceLight),
              ),
            ),
            onSubmitted: (_) => _bagla(),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _bagla,
            style: FilledButton.styleFrom(
              backgroundColor: SQLVeyatTheme.accent,
              foregroundColor: SQLVeyatTheme.voidColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('BAĞLA',
                style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
          ),
          if (_mesaj != null) ...[
            const SizedBox(height: 18),
            Text(_mesaj!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: _ok
                        ? SQLVeyatTheme.success
                        : SQLVeyatTheme.error)),
          ],
        ],
      ),
    );
  }
}
