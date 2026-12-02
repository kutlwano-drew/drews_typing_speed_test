import 'package:easy_localization/easy_localization.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import '../core/localization/app_localizations.dart';
import '../core/services/app_store.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/challenges/challenges_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/history/history_screen.dart';
import '../features/goals/goals_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/typing_test/typing_test_screen.dart';
import 'shell.dart';
import 'theme/app_theme.dart';

final AppStore appStore = AppStore();

class DrewsTypingApp extends StatefulWidget {
  const DrewsTypingApp({super.key});
  @override
  State<DrewsTypingApp> createState() => _DrewsTypingAppState();
}

class _DrewsTypingAppState extends State<DrewsTypingApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(child: child, store: appStore),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
          GoRoute(
            path: '/typing',
            builder: (_, __) => const TypingTestScreen(),
          ),
          GoRoute(
            path: '/practice',
            builder: (_, __) => const PracticeScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (_, __) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/challenges',
            builder: (_, __) => const ChallengesScreen(),
          ),
          GoRoute(path: '/goals', builder: (_, __) => const GoalsScreen()),
          GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
  @override
  void initState() {
    super.initState();
    _initializeStore();
  }

  Future<void> _initializeStore() async {
    await appStore.load();
    if (!mounted || !appStore.needsLanguageChoice) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showFirstLaunchLanguagePicker();
    });
  }

  Future<void> _showFirstLaunchLanguagePicker() async {
    final selected = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text('Choose your language'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in const [
              ('en', 'GB', 'English'),
              ('zh', 'CN', 'Mandarin'),
              ('ar', 'SA', 'Arabic'),
              ('hi', 'IN', 'Hindi'),
              ('tn', 'BW', 'Setswana'),
            ])
              ListTile(
                leading: CountryFlag.fromCountryCode(item.$2),
                title: Text(item.$3),
                onTap: () => Navigator.pop(ctx, item.$1),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (selected != null) await context.setLocale(Locale(selected));
    await appStore.markLanguageSelected();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSetswana = context.locale.languageCode == 'tn';
    final delegates = context.localizationDelegates.where((delegate) {
      if (!isSetswana) return true;
      return !identical(delegate, GlobalMaterialLocalizations.delegate) &&
          !identical(delegate, GlobalCupertinoLocalizations.delegate);
    }).toList();
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) => MaterialApp.router(
        title: 'Drews Typing Speed Tester',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(font: appStore.uiFont),
        darkTheme: AppTheme.dark(font: appStore.uiFont),
        themeMode: appStore.isDark ? ThemeMode.dark : ThemeMode.light,
        routerConfig: _router,
        locale: context.locale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: [
          if (isSetswana) const TnMaterialLocalizationsDelegate(),
          if (isSetswana) const TnCupertinoLocalizationsDelegate(),
          ...delegates,
        ],
      ),
    );
  }
}
