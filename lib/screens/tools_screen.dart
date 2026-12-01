// Araçlar — kategorize edilmiş, Termux üzerinden gerçekten çalışan komutlar
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/tool_catalog.dart';
import '../services/session_store.dart';
import '../services/termux_service.dart';
import '../theme.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});
  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  final _store = SessionStore();
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final cats = toolCatalog
        .map((c) => ToolCategory(
              title: c.title,
              icon: c.icon,
              color: c.color,
              tools: c.tools
                  .where((t) =>
                      q.isEmpty ||
                      t.name.toLowerCase().contains(q) ||
                      t.desc.toLowerCase().contains(q))
                  .toList(),
            ))
        .where((c) => c.tools.isNotEmpty)
        .toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 120),
        children: [
          const ScreenHeader(
            title: 'Araçlar',
            subtitle: 'Termux üzerinden çalışan ${_toolCount} komut',
          ),
          _buildSearch(),
          if (cats.isEmpty) _buildEmpty(),
          ...cats.map(_buildCategory),
          const SizedBox(height: 10),
          _buildNote(),
        ],
      ),
    );
  }

  static const _toolCount = 23;

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _search,
        onChanged: (v) => setState(() => _query = v),
        style: const TextStyle(fontSize: 13, color: SQLVeyatTheme.textPrimary),
        decoration: InputDecoration(
          hintText: 'Araç ara…',
          prefixIcon: const Icon(Icons.search_rounded,
              size: 18, color: SQLVeyatTheme.textMuted),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 16),
                  onPressed: () {
                    _search.clear();
                    setState(() => _query = '');
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded,
              size: 40, color: SQLVeyatTheme.textMuted.withOpacity(0.6)),
          const SizedBox(height: 10),
          const Text(
            'Eşleşen araç yok',
            style: TextStyle(fontSize: 12.5, color: SQLVeyatTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(ToolCategory c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(
          c.title,
          trailing: Text(
            '${c.tools.length}',
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'monospace',
              color: SQLVeyatTheme.textMuted,
            ),
          ),
        ),
        ...c.tools.map((t) => _buildToolRow(t)),
      ],
    );
  }

  Widget _buildToolRow(ToolDef t) {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      glow: t.color,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => _open(t),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: t.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: t.color.withOpacity(0.28)),
            ),
            child: Icon(t.icon, size: 16, color: t.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  t.desc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10.5, color: SQLVeyatTheme.textMuted),
                ),
              ],
            ),
          ),
          const Icon(Icons.play_arrow_rounded,
              size: 18, color: SQLVeyatTheme.textMuted),
        ],
      ),
    );
  }

  void _open(ToolDef t) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: SQLVeyatTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            border: Border(
              top: BorderSide(color: SQLVeyatTheme.surfaceLight),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: SQLVeyatTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(t.icon, color: t.color, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: SQLVeyatTheme.textPrimary,
                      ),
                    ),
                  ),
                  const VeyatBadge('TERMUX'),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                t.desc,
                style: const TextStyle(
                    fontSize: 12, color: SQLVeyatTheme.textSecondary),
              ),
              if (t.input != ToolInput.none) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  style: const TextStyle(
                      fontFamily: 'monospace', fontSize: 13),
                  decoration: InputDecoration(
                    labelText: switch (t.input) {
                      ToolInput.host => 'Hedef (host / IP)',
                      ToolInput.url => 'Hedef URL',
                      ToolInput.file => 'Dosya yolu',
                      ToolInput.none => 'Hedef',
                    },
                    hintText: t.hint,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF04050C),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: SQLVeyatTheme.surfaceLight),
                ),
                child: Text(
                  t.build(t.input == ToolInput.none ? '' : '<hedef>'),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    height: 1.4,
                    color: SQLVeyatTheme.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(
                            color: SQLVeyatTheme.surfaceHigh),
                      ),
                      child: const Text('İPTAL'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _run(t, ctrl.text.trim());
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 17),
                      label: const Text('ÇALIŞTIR'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _run(ToolDef t, String target) async {
    if (t.input != ToolInput.none && target.isEmpty) {
      _snack('Hedef gerekli');
      return;
    }
    if (TermuxService.state != TermuxState.ready) {
      final s = await TermuxService.init();
      if (s != TermuxState.ready) {
        _snack('Termux hazır değil — panelden bağlantıyı kurun.');
        return;
      }
    }
    final cmd = t.build(target);
    final rec = _store.start(cmd, title: t.name);
    final ok = await TermuxService.run(cmd);
    if (!ok) {
      _store.finish(rec.id, -1);
      _snack('Başlatılamadı');
      return;
    }
    _snack('${t.name} çalışıyor — çıktı terminalde');
  }

  Widget _buildNote() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 13, color: SQLVeyatTheme.textMuted),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'Araçlar Termux içinde çalışır; çıktılar terminal sekmesinde görünür. '
              'Bazı araçlar için ek paket gerekebilir (dig, whois, traceroute).',
              style: TextStyle(
                fontSize: 10,
                height: 1.5,
                color: SQLVeyatTheme.textMuted.withOpacity(0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _snack(String m) {
    if (!mounted) return;
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }
}
