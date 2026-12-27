import 'package:letters_app/l10n/strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/letter_db.dart';
import 'pages/box_page.dart';
import 'pages/draw_and_read.dart';
import 'pages/write_page.dart';
import 'ui/letter_widgets.dart';
import 'ui/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const WangRiApp());
}

class WangRiApp extends StatelessWidget {
  const WangRiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: Lang.code,
      builder: (context, langCode, _) {
        return MaterialApp(
          title: tr("往日来信"),
          debugShowCheckedModeBanner: false,
          locale: Locale(langCode),
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.bg,
            splashColor: AppColors.accent.withOpacity(0.08),
            highlightColor: Colors.transparent,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.accent,
              surface: AppColors.bg,
              primary: AppColors.accent,
            ),
          ),
          home: const BootScreen(),
        );
      },
    );
  }
}

class BootScreen extends StatefulWidget {
  const BootScreen({super.key});

  @override
  State<BootScreen> createState() => _BootScreenState();
}

class _BootScreenState extends State<BootScreen> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await LetterDb.init();
    final s = await LetterDb.loadSettings();
    Lang.applyPref((s['app_lang'] as String?) ?? 'system');
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return const MainShell();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WaxSeal(size: 86),
            SizedBox(height: 26),
            Text(tr("往日来信"), style: TextStyle(fontFamily: kFontFamily, fontSize: 30, letterSpacing: 4, color: AppColors.ink)),
            SizedBox(height: 10),
            Text(tr("正在拆开时光的封蜡…"), style: TextStyle(fontFamily: kFontFamily, fontSize: 14, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  int _lettersVersion = 0;

  void _switchTab(int idx) {
    setState(() {
      _tabIndex = idx;
      if (idx == 1 || idx == 2) _lettersVersion++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tabIndex,
          children: [
            WritePage(onSaved: () => _switchTab(1)),
            BoxPage(version: _lettersVersion, onChanged: () => setState(() => _lettersVersion++)),
            DrawPage(version: _lettersVersion, onSwitchTab: _switchTab),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tabIndex,
          onTap: _switchTab,
          backgroundColor: Color(0xFFFBF7EF),
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.edit_outlined), activeIcon: Icon(Icons.edit), label: tr("写信")),
            BottomNavigationBarItem(icon: Icon(Icons.markunread_mailbox_outlined), activeIcon: Icon(Icons.markunread_mailbox), label: tr("信箱")),
            BottomNavigationBarItem(icon: Icon(Icons.mail_outline), activeIcon: Icon(Icons.markunread_outlined), label: tr("拆信")),
          ],
        ),
      ),
    );
  }
}
