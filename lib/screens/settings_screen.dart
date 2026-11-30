# Ayarlar Ekranı
import 'package:flutter/material.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _autoScroll = true;
  bool _confirmDangerous = true;
  double _fontSize = 14;
  bool _saveOutput = true;
  bool _notifyOnComplete = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 60, 16, 100),
        children: [
          Text(
            'Ayarlar',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: SQLVeyatTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          // Genel
          _buildSectionTitle('GENEL'),
          _buildSwitchTile(
            icon: Icons.notifications_rounded,
            title: 'Bildirimler',
            subtitle: 'Görev tamamlanınca bildirim göster',
            value: _notifications,
            onChanged: (v) => setState(() => _notifications = v),
          ),
          _buildSwitchTile(
            icon: Icons.vertical_align_bottom_rounded,
            title: 'Otomatik Kaydırma',
            subtitle: 'Terminal çıktısında otomatik aşağı kaydır',
            value: _autoScroll,
            onChanged: (v) => setState(() => _autoScroll = v),
          ),
          _buildSwitchTile(
            icon: Icons.warning_amber_rounded,
            title: 'Tehlikeli İşlem Onayı',
            subtitle: 'Tehlikeli işlemler için onay iste',
            value: _confirmDangerous,
            onChanged: (v) => setState(() => _confirmDangerous = v),
          ),
          const SizedBox(height: 16),
          // Terminal
          _buildSectionTitle('TERMINAL'),
          _buildSliderTile(
            icon: Icons.text_fields_rounded,
            title: 'Font Boyutu',
            value: _fontSize,
            min: 10,
            max: 24,
            onChanged: (v) => setState(() => _fontSize = v),
          ),
          _buildSwitchTile(
            icon: Icons.save_rounded,
            title: 'Çıktı Kaydetme',
            subtitle: 'Terminal çıktısını otomatik kaydet',
            value: _saveOutput,
            onChanged: (v) => setState(() => _saveOutput = v),
          ),
          _buildSwitchTile(
            icon: Icons.notifications_active_rounded,
            title: 'Komut Tamamlanınca Bildirim',
            subtitle: 'Komut bitince bildirim göster',
            value: _notifyOnComplete,
            onChanged: (v) => setState(() => _notifyOnComplete = v),
          ),
          const SizedBox(height: 16),
          // Depolama
          _buildSectionTitle('DEPOLAMA'),
          GlassCard(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache temizlendi')),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: SQLVeyatTheme.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.cleaning_services_rounded, color: SQLVeyatTheme.warning, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cache Temizle',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: SQLVeyatTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Geçici dosyaları sil',
                        style: TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: SQLVeyatTheme.textSecondary.withOpacity(0.4)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Hakkında
          _buildSectionTitle('HAKKINDA'),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [SQLVeyatTheme.accent, SQLVeyatTheme.success],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.database_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SQL VEYAT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: SQLVeyatTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'v1.600.0',
                          style: TextStyle(fontSize: 12, color: SQLVeyatTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Security Research Platform\nEğitim amaçlıdır. Kullanım kullanıcı sorumluluğundadır.',
                  style: TextStyle(fontSize: 12, color: SQLVeyatTheme.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildInfoChip('Telegram', 't.me/+CCJ6lpyYEgkxYmRk'),
                    const SizedBox(width: 8),
                    _buildInfoChip('E-posta', 'sql.veyat@gmail.com'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: SQLVeyatTheme.textSecondary,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: SQLVeyatTheme.surfaceLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: SQLVeyatTheme.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: SQLVeyatTheme.accent,
            activeTrackColor: SQLVeyatTheme.accent.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderTile({
    required IconData icon,
    required String title,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: SQLVeyatTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: SQLVeyatTheme.textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                '${value.toInt()}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: SQLVeyatTheme.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min).toInt()),
            onChanged: onChanged,
            activeColor: SQLVeyatTheme.accent,
            inactiveColor: SQLVeyatTheme.surfaceLight,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: SQLVeyatTheme.surfaceLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 10, color: SQLVeyatTheme.textSecondary),
      ),
    );
  }
}
