# Ana Dashboard — 3D kartlar, istatistikler, sistem durumu
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme.dart';
import '../services/termux_service.dart';
import '../services/task_manager.dart';
import '../services/system_monitor.dart';
import 'reports_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _taskManager = TaskManager();
  final _systemMonitor = SystemMonitor();
  StreamSubscription? _taskSub;
  StreamSubscription? _statusSub;
  Timer? _pollTimer;

  bool _terminalOnline = false;
  Map<String, int> _stats = {'total': 0, 'running': 0, 'completed': 0, 'failed': 0};
  bool _networkOnline = false;
  double _storageUsed = 0, _storageTotal = 0;
  int _reportCount = 0, _projectCount = 0;

  @override
  void initState() {
    super.initState();
    _taskSub = _taskManager.tasksStream.listen((_) => _refreshStats());
    _statusSub = TermuxService.statusStream.listen((online) {
      setState(() => _terminalOnline = online);
    });
    _refreshAll();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) => _refreshAll());
  }

  void _refreshStats() {
    setState(() {
      _stats = _taskManager.stats;
    });
  }

  Future<void> _refreshAll() async {
    final status = await _systemMonitor.getStatus();
    final termuxRunning = await TermuxService.isRunning();
    if (mounted) {
      setState(() {
        _networkOnline = status.networkOnline;
        _storageUsed = status.storageUsedGB;
        _storageTotal = status.storageTotalGB;
        _terminalOnline = termuxRunning;
        _stats = _taskManager.stats;
      });
    }
  }

  @override
  void dispose() {
    _taskSub?.cancel();
    _statusSub?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Üst başlık
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Logo
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [SQLVeyatTheme.accent, SQLVeyatTheme.success],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: SQLVeyatTheme.accent.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          FontAwesomeIcons.database,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SQL VEYAT',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: SQLVeyatTheme.textPrimary,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            'Security Research Platform',
                            style: TextStyle(
                              fontSize: 11,
                              color: SQLVeyatTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: SQLVeyatTheme.accent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: SQLVeyatTheme.accent.withOpacity(0.3)),
                        ),
                        child: Text(
                          'v1.600.0',
                          style: TextStyle(
                            fontSize: 11,
                            color: SQLVeyatTheme.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Sistem durumu
                  _buildSystemStatus(),
                ],
              ).animate(on: const Interval(), slideY: const From(0.5), opacity: 0),
            ),
          ),
          // İstatistik kartları
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _buildStatCard(
                    icon: FontAwesomeIcons.tasks,
                    label: 'GÖREVLER',
                    value: '${_stats['total'] ?? 0}',
                    color: SQLVeyatTheme.accent,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    icon: FontAwesomeIcons.check,
                    label: 'TAMAMLANDI',
                    value: '${_stats['completed'] ?? 0}',
                    color: SQLVeyatTheme.success,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    icon: FontAwesomeIcons.xmark,
                    label: 'HATA',
                    value: '${_stats['failed'] ?? 0}',
                    color: SQLVeyatTheme.error,
                  ),
                ],
              ),
            ).animate(on: const Interval(), slideY: const From(0.3), opacity: 0, delay: const Duration(milliseconds: 100)),
          ),
          // Ana menü kartları
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  _buildMenuCard(
                    icon: Icons.terminal_rounded,
                    title: 'Terminal',
                    desc: 'Uygulamanın dahili terminalini aç',
                    color: SQLVeyatTheme.accent,
                    onTap: () => _openTerminal(),
                  ),
                  _buildMenuCard(
                    icon: Icons.build_rounded,
                    title: 'Araçlar',
                    desc: 'Network, Web, OSINT, Dosya analiz araçları',
                    color: SQLVeyatTheme.success,
                    onTap: () => _openTools(),
                  ),
                  _buildMenuCard(
                    icon: Icons.folder_rounded,
                    title: 'Projeler',
                    desc: 'Çalışma alanlarınızı yönetin',
                    color: SQLVeyatTheme.warning,
                    onTap: () => _openProjects(),
                  ),
                  _buildMenuCard(
                    icon: Icons.description_rounded,
                    title: 'Raporlar',
                    desc: 'Sonuçları ve raporları görüntüleyin',
                    color: SQLVeyatTheme.error,
                    onTap: () => _openReports(),
                  ),
                ],
              ),
            ).animate(on: const Interval(), slideY: const From(0.3), opacity: 0, delay: const Duration(milliseconds: 200)),
          ),
          // Hızlı işlemler
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildQuickAction(
                      icon: Icons.play_arrow_rounded,
                      label: 'Terminal Başlat',
                      onTap: () => TermuxService.start(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildQuickAction(
                      icon: Icons.stop_rounded,
                      label: 'Durdur',
                      onTap: () => TermuxService.stop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildQuickAction(
                      icon: Icons.refresh_rounded,
                      label: 'Yenile',
                      onTap: _refreshAll,
                    ),
                  ),
                ],
              ),
            ).animate(on: const Interval(), slideY: const From(0.3), opacity: 0, delay: const Duration(milliseconds: 300)),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SQLVeyatTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SQLVeyatTheme.surfaceLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusDot(online: _terminalOnline, label: 'TERMINAL'),
              StatusDot(online: _networkOnline, label: 'NETWORK'),
              StatusDot(online: true, label: 'STORAGE'),
              StatusDot(online: _stats['running'] == 0, label: 'TASKS'),
            ],
          ),
          const SizedBox(height: 12),
          // Storage bar
          if (_storageTotal > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Depolama',
                      style: TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
                    ),
                    Text(
                      '${_storageUsed.toStringAsFixed(1)} / ${_storageTotal.toStringAsFixed(0)} GB',
                      style: TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _storageTotal > 0 ? _storageUsed / _storageTotal : 0,
                    minHeight: 6,
                    backgroundColor: SQLVeyatTheme.surfaceLight,
                    valueColor: AlwaysStoppedAnimation(
                      _storageUsed / _storageTotal > 0.8
                          ? SQLVeyatTheme.error
                          : SQLVeyatTheme.accent,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required String label, required String value, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SQLVeyatTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SQLVeyatTheme.surfaceLight),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: SQLVeyatTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: SQLVeyatTheme.textSecondary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String desc,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 12, color: SQLVeyatTheme.textSecondary),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: SQLVeyatTheme.textSecondary.withOpacity(0.5)),
        ],
      ),
    );
  }

  Widget _buildQuickAction({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: SQLVeyatTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SQLVeyatTheme.surfaceLight),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: SQLVeyatTheme.accent),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: SQLVeyatTheme.textSecondary),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _openTerminal() {
    // Bottom nav'a geç (index 2)
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openTools() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openProjects() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openReports() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportsScreen()),
    );
  }
}
