# Projeler Ekranı
import 'package:flutter/material.dart';
import '../theme.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final List<_Project> _projects = [
    _Project(
      name: 'test.com Pentest',
      created: '2026-11-28',
      lastActivity: '2026-11-29',
      files: 42,
      reports: 3,
      status: 'READY',
    ),
    _Project(
      name: 'OSINT Araştırma',
      created: '2026-11-25',
      lastActivity: '2026-11-28',
      files: 18,
      reports: 1,
      status: 'ACTIVE',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 60, 16, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Projeler',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: SQLVeyatTheme.textPrimary,
                ),
              ),
              ElevatedButton(
                onPressed: _newProject,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, size: 16),
                    SizedBox(width: 4),
                    Text('YENİ'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_projects.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_rounded, size: 64, color: SQLVeyatTheme.textSecondary.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  const Text(
                    'Henüz proje yok',
                    style: TextStyle(color: SQLVeyatTheme.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            )
          else
            ..._projects.map((p) => _buildProjectCard(p)),
        ],
      ),
    );
  }

  Widget _buildProjectCard(_Project p) {
    return GlassCard(
      onTap: () {
        // Proje dashboard aç
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (p.status == 'READY' ? SQLVeyatTheme.success : SQLVeyatTheme.warning).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  p.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: p.status == 'READY' ? SQLVeyatTheme.success : SQLVeyatTheme.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildInfoItem(Icons.calendar_today, p.created),
              const SizedBox(width: 16),
              _buildInfoItem(Icons.access_time, 'Son: ${p.lastActivity}'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStatBadge('${p.files} dosya', SQLVeyatTheme.accent),
              const SizedBox(width: 8),
              _buildStatBadge('${p.reports} rapor', SQLVeyatTheme.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: SQLVeyatTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }

  void _newProject() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SQLVeyatTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Yeni Proje',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Proje Adı'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Açıklama'),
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
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                setState(() {
                  _projects.insert(
                    0,
                    _Project(
                      name: name,
                      created: DateTime.now().toIso8601String().substring(0, 10),
                      lastActivity: DateTime.now().toIso8601String().substring(0, 10),
                      files: 0,
                      reports: 0,
                      status: 'READY',
                    ),
                  );
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }
}

class _Project {
  final String name;
  final String created;
  final String lastActivity;
  final int files;
  final int reports;
  final String status;

  const _Project({
    required this.name,
    required this.created,
    required this.lastActivity,
    required this.files,
    required this.reports,
    required this.status,
  });
}
