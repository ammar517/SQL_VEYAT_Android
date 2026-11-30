# Terminal Ekranı — Dark theme, monospace, command history
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../services/termux_service.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});
  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final _outputController = TextEditingController();
  final _commandController = TextEditingController();
  final _scrollController = ScrollController();
  final _outputKey = GlobalKey<ListViewState>();

  StreamSubscription? _outputSub;
  StreamSubscription? _statusSub;
  bool _isRunning = false;
  final List<String> _history = [];
  int _historyIndex = -1;
  String _currentOutput = '';

  @override
  void initState() {
    super.initState();
    _outputSub = TermuxService.outputStream.listen((text) {
      setState(() => _currentOutput += text);
      _autoScroll();
    });
    _statusSub = TermuxService.statusStream.listen((online) {
      setState(() => _isRunning = online);
    });
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final running = await TermuxService.isRunning();
    if (mounted) setState(() => _isRunning = running);
  }

  void _autoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _runCommand() async {
    final cmd = _commandController.text.trim();
    if (cmd.isEmpty) return;

    _history.insert(0, cmd);
    _historyIndex = -1;
    _commandController.clear();

    if (cmd == 'clear' || cmd == 'cls') {
      setState(() => _currentOutput = '');
      return;
    }

    if (cmd == 'start' || cmd == 'boot') {
      setState(() => _currentOutput += '$ $cmd\n');
      await TermuxService.start();
      return;
    }

    if (cmd == 'stop' || cmd == 'kill') {
      setState(() => _currentOutput += '$ $cmd\n');
      await TermuxService.stop();
      return;
    }

    // Normal komut
    setState(() => _currentOutput += '$ $cmd\n');
    final result = await TermuxService.runCommand(cmd);
    // Sonuç stream üzerinden gelir
  }

  void _onCommandSubmitted() => _runCommand();

  void _onCommandChanged(String text) {
    _historyIndex = -1;
  }

  void _historyUp() {
    if (_historyIndex < _history.length - 1) {
      _historyIndex++;
      _commandController.text = _history[_historyIndex];
      _commandController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commandController.text.length),
      );
    }
  }

  void _historyDown() {
    if (_historyIndex > 0) {
      _historyIndex--;
      _commandController.text = _history[_historyIndex];
    } else {
      _historyIndex = -1;
      _commandController.clear();
    }
  }

  void _clearTerminal() {
    setState(() => _currentOutput = '');
  }

  void _copyOutput() {
    Clipboard.setData(ClipboardData(text: _currentOutput));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terminal çıktısı kopyalandı'), duration: Duration(seconds: 1)),
    );
  }

  void _selectAll() {
    final selection = TextSelection(
      baseOffset: 0,
      extentOffset: _currentOutput.length,
    );
    // Basit seçimi
    Clipboard.setData(ClipboardData(text: _currentOutput));
  }

  @override
  void dispose() {
    _outputSub?.cancel();
    _statusSub?.cancel();
    _outputController.dispose();
    _commandController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Üst bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 12),
            decoration: BoxDecoration(
              color: SQLVeyatTheme.surface,
              border: Border(bottom: BorderSide(color: SQLVeyatTheme.surfaceLight)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.terminal_rounded,
                  color: _isRunning ? SQLVeyatTheme.success : SQLVeyatTheme.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'SQL_VEYAT Terminal',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: SQLVeyatTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                // Durum
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (_isRunning ? SQLVeyatTheme.success : SQLVeyatTheme.error).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (_isRunning ? SQLVeyatTheme.success : SQLVeyatTheme.error).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    _isRunning ? 'RUNNING' : 'STOPPED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _isRunning ? SQLVeyatTheme.success : SQLVeyatTheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Terminal çıktısı
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF050510),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SQLVeyatTheme.surfaceLight),
              ),
              child: _currentOutput.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.terminal_rounded, size: 48, color: SQLVeyatTheme.textSecondary.withOpacity(0.3)),
                          const SizedBox(height: 12),
                          Text(
                            'Terminal hazır.\n"start" yazarak SQL_VEYAT\'ı başlatın.',
                            style: TextStyle(
                              color: SQLVeyatTheme.textSecondary.withOpacity(0.5),
                              fontSize: 13,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      controller: _scrollController,
                      children: [
                        SelectableText(
                          _currentOutput,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: SQLVeyatTheme.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          // Alt komut satırı
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SQLVeyatTheme.surface,
              border: Border(top: BorderSide(color: SQLVeyatTheme.surfaceLight)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ara butonlar
                Row(
                  children: [
                    _buildToolbarButton(Icons.clear_all, 'Temizle', _clearTerminal),
                    _buildToolbarButton(Icons.copy_rounded, 'Kopyala', _copyOutput),
                    _buildToolbarButton(Icons.stop_circle_rounded, 'Durdur', () => TermuxService.stop()),
                    const Spacer(),
                    if (_isRunning)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: SQLVeyatTheme.warning.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Process running...',
                          style: TextStyle(fontSize: 10, color: SQLVeyatTheme.warning),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                // Komut input
                Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Text(
                        '$',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 16,
                          color: SQLVeyatTheme.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _commandController,
                        onSubmitted: (_) => _runCommand(),
                        onChanged: _onCommandChanged,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          color: SQLVeyatTheme.textPrimary,
                        ),
                        cursorColor: SQLVeyatTheme.accent,
                        decoration: const InputDecoration(
                          hintText: 'Komut girin... (start, stop, clear)',
                          hintStyle: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            color: SQLVeyatTheme.textSecondary,
                          ),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _runCommand,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        backgroundColor: SQLVeyatTheme.accent,
                        foregroundColor: SQLVeyatTheme.background,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'RUN',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: SQLVeyatTheme.surfaceLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: SQLVeyatTheme.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: SQLVeyatTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
