# Araçlar Ekranı — Kategorize edilmiş araçlar
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 60, 16, 100),
        children: [
          Text(
            'Araçlar',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: SQLVeyatTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Güvenli araştırma araçları',
            style: TextStyle(fontSize: 13, color: SQLVeyatTheme.textSecondary),
          ),
          const SizedBox(height: 20),
          // Network
          _buildCategory(
            icon: Icons.wifi_rounded,
            title: 'Network',
            color: SQLVeyatTheme.accent,
            tools: [
              _ToolDef(icon: FontAwesomeIcons.wifi, name: 'Connection Diagnostics', desc: 'Bağlantı durumunu kontrol et'),
              _ToolDef(icon: FontAwesomeIcons.dns, name: 'DNS Diagnostics', desc: 'DNS çözümleme testi'),
              _ToolDef(icon: FontAwesomeIcons.network_wired, name: 'Interface Info', desc: 'Ağ arayüz bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.globe, name: 'Network Info', desc: 'IP, Gateway, DNS bilgileri'),
            ],
          ),
          // Web
          _buildCategory(
            icon: Icons.language_rounded,
            title: 'Web Diagnostics',
            color: SQLVeyatTheme.success,
            tools: [
              _ToolDef(icon: FontAwesomeIcons.browser, name: 'HTTP Diagnostics', desc: 'HTTP status, headers, redirects'),
              _ToolDef(icon: FontAwesomeIcons.shield_halved, name: 'TLS Information', desc: 'TLS sertifika bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.arrows_rotate_right, name: 'Redirect Analysis', desc: 'Yönlendirme zinciri analizi'),
              _ToolDef(icon: FontAwesomeIcons.file_code, name: 'Response Analysis', desc: 'Yanıt içeriği analizi'),
            ],
          ),
          // OSINT
          _buildCategory(
            icon: Icons.search_rounded,
            title: 'OSINT',
            color: SQLVeyatTheme.warning,
            tools: [
              _ToolDef(icon: FontAwesomeIcons.domain_name, name: 'Domain Information', desc: 'Domain bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.dns, name: 'DNS Information', desc: 'DNS kayıtları'),
              _ToolDef(icon: FontAwesomeIcons.user_magnifying_glass, name: 'WHOIS', desc: 'WHOIS sorgusu'),
              _ToolDef(icon: FontAwesomeIcons.tags, name: 'Public Metadata', desc: 'Halka açık metadata'),
              _ToolDef(icon: FontAwesomeIcons.file, name: 'File Metadata', desc: 'Dosya metadata analizi'),
            ],
          ),
          // File
          _buildCategory(
            icon: Icons.insert_drive_file_rounded,
            title: 'File Analysis',
            color: SQLVeyatTheme.error,
            tools: [
              _ToolDef(icon: FontAwesomeIcons.fingerprint, name: 'Hash Calculator', desc: 'MD5, SHA-256 hash'),
              _ToolDef(icon: FontAwesomeIcons.file_info, name: 'File Information', desc: 'Dosya bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.archive, name: 'Archive Info', desc: 'Arşiv içeriği'),
              _ToolDef(icon: FontAwesomeIcons.magnifying_glass, name: 'Metadata Viewer', desc: 'Metadata görüntüleyici'),
            ],
          ),
          // System
          _buildCategory(
            icon: Icons.memory_rounded,
            title: 'System',
            color: const Color(0xFFbb86fc),
            tools: [
              _ToolDef(icon: FontAwesomeIcons.mobile, name: 'Device Info', desc: 'Cihaz bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.hdd, name: 'Storage Info', desc: 'Depolama bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.gear, name: 'Runtime Info', desc: 'Çalışma zamanı bilgileri'),
              _ToolDef(icon: FontAwesomeIcons.server, name: 'Environment', desc: 'Ortam bilgileri'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategory({
    required IconData icon,
    required String title,
    required Color color,
    required List<_ToolDef> tools,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SQLVeyatTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tools.map((tool) => _buildToolRow(tool, color)),
        ],
      ),
    );
  }

  Widget _buildToolRow(_ToolDef tool, Color color) {
    return InkWell(
      onTap: () {
        _showToolDialog(context, tool);
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(tool.icon, size: 16, color: color.withOpacity(0.7)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: SQLVeyatTheme.textPrimary,
                    ),
                  ),
                  Text(
                    tool.desc,
                    style: const TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 18, color: SQLVeyatTheme.textSecondary.withOpacity(0.4)),
          ],
        ),
      ),
    );
  }

  void _showToolDialog(BuildContext context, _ToolDef tool) {
    final targetController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SQLVeyatTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(tool.icon, color: SQLVeyatTheme.accent, size: 20),
            const SizedBox(width: 10),
            Text(
              tool.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: SQLVeyatTheme.textPrimary,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tool.desc,
              style: const TextStyle(fontSize: 13, color: SQLVeyatTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: targetController,
              decoration: const InputDecoration(
                labelText: 'Target',
                hintText: 'https://example.com',
              ),
            ),
            const SizedBox(height: 8),
            const CheckboxListTile(
              title: Text('Follow Redirects', style: TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            const CheckboxListTile(
              title: Text('Save Results', style: TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${tool.name} başlatıldı: ${targetController.text}'),
                  backgroundColor: SQLVeyatTheme.success,
                ),
              );
            },
            child: const Text('START'),
          ),
        ],
      ),
    );
  }
}

class _ToolDef {
  final IconData icon;
  final String name;
  final String desc;
  const _ToolDef({required this.icon, required this.name, required this.desc});
}
