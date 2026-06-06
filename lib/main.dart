import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/platform_utils.dart';
import 'features/configuracoes/configuracoes_provider.dart';
import 'features/configuracoes/perfil_provider.dart';
import 'features/configuracoes/mais_screen.dart';
import 'features/lancamentos/lancamentos_provider.dart';
import 'features/dashboard/streak_provider.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/lancamentos/lancamentos_screen.dart';
import 'features/calculadoras/calculadoras_screen.dart';
import 'features/relatorios/relatorios_screen.dart';
import 'features/metas/metas_provider.dart';
import 'features/metas/metas_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'shared/services/app_open_ad_service.dart';
import 'shared/services/interstitial_ad_service.dart';
import 'shared/services/notification_service.dart';

final _appOpenAdService = AppOpenAdService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Banco de dados em desktop (Windows/Linux/macOS) usa o backend FFI.
  // Em Android/iOS o sqflite nativo é usado automaticamente.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // AdMob — somente Android/iOS
  if (isAdSupported) {
    await MobileAds.instance.initialize();
    _appOpenAdService.init();
    InterstitialAdService.instance.preload();
  }

  // Notificações (diária 20h, semanal domingo 10h) — Android/iOS
  await NotificationService.init();

  await initializeDateFormatting('pt_BR', null);

  if (isAdSupported) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  runApp(const FinanceiroFacilApp());
}

class FinanceiroFacilApp extends StatelessWidget {
  const FinanceiroFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConfiguracoesProvider()..init()),
        ChangeNotifierProvider(create: (_) => PerfilProvider()..init()),
        ChangeNotifierProvider(create: (_) => LancamentosProvider()..init()),
        ChangeNotifierProvider(create: (_) => StreakProvider()..init()),
        ChangeNotifierProvider(create: (_) => MetasProvider()..init()),
      ],
      child: Consumer<ConfiguracoesProvider>(
        builder: (context, config, _) => MaterialApp(
          title: 'FinanceiroFácil',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: config.themeMode,
          home: const _RootGate(),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('pt', 'BR'), Locale('en', 'US')],
          locale: const Locale('pt', 'BR'),
        ),
      ),
    );
  }
}

/// Decide entre onboarding (primeira vez) e a tela principal.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<PerfilProvider>();
    if (!perfil.inicializado) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return perfil.onboardingDone
        ? const MainScreen()
        : const OnboardingScreen();
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const List<_NavItem> _navItems = [
    _NavItem(Icons.home_outlined, Icons.home, 'Início'),
    _NavItem(Icons.list_alt_outlined, Icons.list_alt, 'Lançar'),
    _NavItem(Icons.calculate_outlined, Icons.calculate, 'Calc'),
    _NavItem(Icons.flag_outlined, Icons.flag, 'Metas'),
    _NavItem(Icons.pie_chart_outline, Icons.pie_chart, 'Relatórios'),
    _NavItem(Icons.more_horiz, Icons.more_horiz, 'Mais'),
  ];

  static const List<Widget> _screens = [
    DashboardScreen(),
    LancamentosScreen(),
    CalculadorasScreen(),
    MetasScreen(),
    RelatoriosScreen(),
    MaisScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: _navItems
            .map((item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon),
                  label: item.label,
                ))
            .toList(),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
