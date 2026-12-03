import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:window_manager/window_manager.dart';

import 'app/app.dart';
import 'core/localization/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EasyLocalization.ensureInitialized();

  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    fullScreen: true,
    center: true,
    title: "Drew's Typing Speed Test",
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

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
}
