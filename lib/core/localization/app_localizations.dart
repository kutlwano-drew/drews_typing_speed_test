import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const List<Locale> appSupportedLocales = [
  Locale('en'), Locale('zh'), Locale('hi'), Locale('ar'), Locale('tn'),
];

class TnMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const TnMaterialLocalizationsDelegate();
  @override bool isSupported(Locale locale) => locale.languageCode == 'tn';
  @override Future<MaterialLocalizations> load(Locale locale) => GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  @override bool shouldReload(TnMaterialLocalizationsDelegate old) => false;
}

class TnCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const TnCupertinoLocalizationsDelegate();
  @override bool isSupported(Locale locale) => locale.languageCode == 'tn';
  @override Future<CupertinoLocalizations> load(Locale locale) => GlobalCupertinoLocalizations.delegate.load(const Locale('en'));
  @override bool shouldReload(TnCupertinoLocalizationsDelegate old) => false;
}
