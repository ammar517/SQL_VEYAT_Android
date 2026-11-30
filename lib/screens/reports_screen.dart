# Raporlar Ekranı
import 'package:flutter/material.dart';
import '../theme.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Raporlar'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        children: [
          // Özet
          GlassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Toplam Rapor',
                      style: TextStyle(fontSize: 12, color: SQLVeyatTheme.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '0',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: SQLVeyatTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: SQLVeyatTheme.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.description_rounded,
                    color: SQLVeyatTheme.accent,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Boş durum
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.description_rounded,
                  size: 64,
                  color: SQLVeyatTheme.textSecondary.withOpacity(0.3),
                ),
                const SizedBox(height: 12),
                Text(
                  'Henüz rapor yok',
                  style: TextStyle(
                    color: SQLVeyatTheme.textSecondary.withOpacity(0.5),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Terminalden çalıştırılan işlemler\nburada rapor olarak görünecek.',
                  style: TextStyle(
                    color: SQLVeyatTheme.textSecondary.withOpacity(0.4),
                    fontSize: 12,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
