// SQL VEYAT — Ana Uygulama
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'screens/tools_screen.dart';
import 'screens/terminal_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/bagla_screen.dart';
import 'services/termux_service.dart';
import 'services/session_store.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: SQLVeyatTheme.voidColor,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  await SessionStore().load();
  await TermuxService.init();
  runApp(const SQLVeyatApp());
}

class SQLVeyatApp extends StatelessWidget {
  const SQLVeyatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQL VEYAT',
      debugShowCheckedModeBanner: false,
      theme: SQLVeyatTheme.dark,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends MainShellProxy {
  int _index = 0;

  @override
  void goTo(int index) {
    if (index < 0 || index >= _icons.length) return;
    setState(() => _index = index);
  }

  static const _icons = [
    Icons.grid_view_rounded,
    Icons.build_rounded,
    Icons.terminal_rounded,
    Icons.link_rounded,
    Icons.folder_rounded,
    Icons.tune_rounded,
  ];

  static const _labels = ['Panel', 'Araçlar', 'Terminal', 'Bağla', 'Projeler', 'Ayarlar'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: DepthBackground(
        child: IndexedStack(
          index: _index,
          children: const [
            HomeScreen(),
            ToolsScreen(),
            TerminalScreen(),
            BaglaScreen(),
            ProjectsScreen(),
            SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildNav(),
    );
  }

  Widget _buildNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      decoration: BoxDecoration(
        color: SQLVeyatTheme.surface.withOpacity(0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SQLVeyatTheme.surfaceLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_icons.length, (i) {
              final selected = _index == i;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _index = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? SQLVeyatTheme.accent.withOpacity(0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? SQLVeyatTheme.accent.withOpacity(0.35)
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _icons[i],
                          size: 21,
                          color: selected
                              ? SQLVeyatTheme.accent
                              : SQLVeyatTheme.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _labels[i],
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? SQLVeyatTheme.accent
                                : SQLVeyatTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
