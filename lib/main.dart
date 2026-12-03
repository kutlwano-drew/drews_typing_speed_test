import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:window_manager/window_manager.dart';

import 'app/app.dart';
import 'core/localization/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EasyLocalization.ensureInitialized();
  await windowManager.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: appSupportedLocales,
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      useOnlyLangCode: true,
      useFallbackTranslations: true,
      saveLocale: true,
      child: const DrewsTypingApp(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await windowManager.setFullScreen(true);
  });
}
