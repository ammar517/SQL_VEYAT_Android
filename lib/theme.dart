// SQL VEYAT Tema — 3D derinlik + glassmorphism
//
// Tasarım dili:
//   - Koyu lacivert zemin, çok katmanlı ışık huzmeleri
//   - Cam yüzeyler: yarı saydam + kenar parlaması + iç gölge
//   - 3B his: üst kenarda açık, alt kenarda koyu kenarlık (bevel) + katmanlı gölge
//   - Vurgu rengi siyan; ikincil vurgu mor (derinlik ayrımı)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SQLVeyatTheme {
  // ── Zemin katmanları ──────────────────────────────────────────────
  static const Color voidColor = Color(0xFF05060F);
  static const Color background = Color(0xFF0A0C1A);
  static const Color surface = Color(0xFF11142B);
  static const Color surfaceLight = Color(0xFF1B2044);
  static const Color surfaceHigh = Color(0xFF252B58);

  // ── Vurgular ──────────────────────────────────────────────────────
  static const Color accent = Color(0xFF00D4FF);
  static const Color accentDim = Color(0xFF0091B3);
  static const Color accentGlow = Color(0x4000D4FF);
  static const Color violet = Color(0xFF7B5CFF);
  static const Color violetGlow = Color(0x337B5CFF);

  // ── Durum ─────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFAB00);
  static const Color error = Color(0xFFFF5252);

  // ── Metin ─────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE8ECF7);
  static const Color textSecondary = Color(0xFF8A93B8);
  static const Color textMuted = Color(0xFF5A6285);

  // ── Kenarlıklar (3B bevel) ────────────────────────────────────────
  static const Color bevelTop = Color(0x33FFFFFF);
  static const Color bevelBottom = Color(0x66000000);

  static TextStyle get font => GoogleFonts.inter(color: textPrimary);

  static TextStyle get fontMono => GoogleFonts.jetBrainsMono(
        color: textPrimary,
        fontSize: 12,
        height: 1.45,
      );

  static TextStyle get label => GoogleFonts.inter(
        color: textSecondary,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      );

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: violet,
          surface: surface,
          error: error,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        cardTheme: const CardTheme(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            side: BorderSide(color: surfaceLight),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0D1024),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: surfaceLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: surfaceLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: accent, width: 1.4),
          ),
          hintStyle: const TextStyle(color: textMuted, fontSize: 13),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: voidColor,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle:
                const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: surfaceLight,
          thickness: 1,
          space: 1,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: surfaceHigh,
          contentTextStyle: const TextStyle(color: textPrimary, fontSize: 13),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        dialogTheme: const DialogTheme(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            side: BorderSide(color: surfaceLight),
          ),
        ),
      );
}

/// Tam ekran 3B zemin — katmanlı ışık huzmeleri + ızgara.
/// Tüm ekranların en altında durur; içerik üstünde yüzer.
class DepthBackground extends StatelessWidget {
  final Widget child;
  final bool grid;

  const DepthBackground({super.key, required this.child, this.grid = true});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.7, -1.1),
                radius: 1.5,
                colors: [Color(0xFF12203F), SQLVeyatTheme.background],
                stops: [0.0, 0.75],
              ),
            ),
          ),
        ),
        Positioned(
          top: -140,
          right: -110,
          child: _Glow(color: SQLVeyatTheme.accent, size: 340, opacity: 0.16),
        ),
        Positioned(
          bottom: -170,
          left: -130,
          child: _Glow(color: SQLVeyatTheme.violet, size: 380, opacity: 0.14),
        ),
        if (grid)
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _GridPainter()),
            ),
          ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _Glow({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withOpacity(opacity), Colors.transparent],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0A00D4FF)
      ..strokeWidth = 1;
    const step = 34.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 3B cam kart — bevel kenarlık, iç parlama, katmanlı gölge.
class GlassCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? glow;
  final bool flat;

  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin,
    this.padding,
    this.glow,
    this.flat = false,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = glow ?? SQLVeyatTheme.accent;
    final radius = BorderRadius.circular(18);

    return Padding(
      padding: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: accentColor.withOpacity(0.08),
          highlightColor: accentColor.withOpacity(0.04),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  SQLVeyatTheme.surface.withOpacity(0.92),
                  SQLVeyatTheme.surface.withOpacity(0.62),
                ],
              ),
              border: Border.all(
                color: accentColor.withOpacity(0.18),
                width: 1,
              ),
              boxShadow: flat
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.55),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: accentColor.withOpacity(0.10),
                        blurRadius: 22,
                        spreadRadius: -6,
                      ),
                    ],
            ),
            child: Stack(
              children: [
                // Üst kenar bevel parlaması
                Positioned(
                  top: 0,
                  left: 14,
                  right: 14,
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(1),
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          accentColor.withOpacity(0.55),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: padding ?? const EdgeInsets.all(16),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Durum noktası — parlayan gösterge.
class StatusDot extends StatelessWidget {
  final bool online;
  final String label;
  final bool neutral;

  const StatusDot({
    super.key,
    required this.online,
    required this.label,
    this.neutral = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = neutral
        ? SQLVeyatTheme.textMuted
        : (online ? SQLVeyatTheme.success : SQLVeyatTheme.error);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: neutral
                ? null
                : [
                    BoxShadow(
                      color: color.withOpacity(0.7),
                      blurRadius: 7,
                      spreadRadius: 1,
                    ),
                  ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: neutral ? SQLVeyatTheme.textMuted : SQLVeyatTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Bölüm başlığı — ince çizgi + etiket.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
            decoration: BoxDecoration(
              color: SQLVeyatTheme.accent,
              borderRadius: BorderRadius.circular(2),
              boxShadow: const [
                BoxShadow(color: SQLVeyatTheme.accentGlow, blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(text, style: SQLVeyatTheme.label),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Ekran başlığı — büyük başlık + alt açıklama.
class ScreenHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> actions;

  const ScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: SQLVeyatTheme.textPrimary,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SQLVeyatTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Küçük rozet.
class VeyatBadge extends StatelessWidget {
  final String text;
  final Color color;

  const VeyatBadge(this.text, {super.key, this.color = SQLVeyatTheme.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.32)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}
