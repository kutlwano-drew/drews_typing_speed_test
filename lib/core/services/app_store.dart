import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/models/typing_result.dart';

class AppStore extends ChangeNotifier {
  static const _historyKey = 'typing_history_v2';
  static const _legacyHistoryKey = 'typing_history_v1';
  String get _activeHistoryKey => 'typing_history_profile_${Uri.encodeComponent(profileName)}';
  final List<TypingResult> history = [];
  bool isDark = true;
  int dailyGoal = 20;
  int weeklyGoalTests = 15;
  String uiFont = 'DM Sans';
  String typingFont = 'Roboto Mono';
  double fontSize = 25;
  bool soundEnabled = false;
  bool punctuationEnabled = true;
  bool numbersEnabled = false;
  bool liveStatsEnabled = true;
  bool smoothScrollEnabled = true;
  bool caretAnimationEnabled = true;
  String keyboardLayout = 'QWERTY';
  String profileName = 'Drew';
  List<String> profiles = ['Drew'];
  bool needsLanguageChoice = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final hasPreviousInstallData = prefs.containsKey('dark_mode') ||
        prefs.containsKey(_historyKey) || prefs.containsKey(_legacyHistoryKey);
    needsLanguageChoice = !(prefs.getBool('language_selected') ?? hasPreviousInstallData);
    isDark = prefs.getBool('dark_mode') ?? true;
    dailyGoal = prefs.getInt('daily_goal') ?? 20;
    weeklyGoalTests = prefs.getInt('weekly_goal_tests') ?? 15;
    uiFont = prefs.getString('ui_font') ?? 'DM Sans';
    typingFont = prefs.getString('typing_font') ?? 'Roboto Mono';
    if (!const ['Roboto Mono','Inconsolata','DM Mono','Space Mono','Source Code Pro','Fira Code'].contains(typingFont)) typingFont = 'Roboto Mono';
    fontSize = prefs.getDouble('font_size') ?? 25;
    soundEnabled = prefs.getBool('sound_enabled') ?? false;
    punctuationEnabled = prefs.getBool('punctuation_enabled') ?? true;
    numbersEnabled = prefs.getBool('numbers_enabled') ?? false;
    liveStatsEnabled = prefs.getBool('live_stats_enabled') ?? true;
    smoothScrollEnabled = prefs.getBool('smooth_scroll_enabled') ?? true;
    caretAnimationEnabled = prefs.getBool('caret_animation_enabled') ?? true;
    keyboardLayout = prefs.getString('keyboard_layout') ?? 'QWERTY';
    profiles = prefs.getStringList('local_profiles') ?? ['Drew'];
    if (profiles.isEmpty) profiles = ['Drew'];
    profileName = prefs.getString('profile_name') ?? profiles.first;
    if (!profiles.contains(profileName)) profiles.add(profileName);
    final raw = prefs.getString(_activeHistoryKey) ?? prefs.getString(_historyKey) ?? prefs.getString(_legacyHistoryKey);
    if (raw != null) {
      try {
        history..clear()..addAll((jsonDecode(raw) as List).map((e) => TypingResult.fromJson(Map<String, dynamic>.from(e as Map))));
        history.sort((a, b) => b.date.compareTo(a.date));
      } catch (_) { history.clear(); }
    }
    notifyListeners();
  }

  Future<void> markLanguageSelected() async {
    needsLanguageChoice = false;
    await (await SharedPreferences.getInstance()).setBool('language_selected', true);
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_activeHistoryKey, encoded);
    if (profileName == 'Drew') await prefs.setString(_historyKey, encoded);
  }
  Future<void> addResult(TypingResult result) async { history.insert(0, result); await _saveHistory(); notifyListeners(); }
  Future<void> deleteResult(String id) async { history.removeWhere((e) => e.id == id); await _saveHistory(); notifyListeners(); }
  Future<void> clearHistory() async { history.clear(); await _saveHistory(); notifyListeners(); }
  Future<void> setDark(bool v) async { isDark=v; await (await SharedPreferences.getInstance()).setBool('dark_mode',v); notifyListeners(); }
  Future<void> setGoal(int v) async { dailyGoal=v; await (await SharedPreferences.getInstance()).setInt('daily_goal',v); notifyListeners(); }
  Future<void> setWeeklyGoal(int v) async { weeklyGoalTests=v; await (await SharedPreferences.getInstance()).setInt('weekly_goal_tests',v); notifyListeners(); }
  Future<void> setFontSize(double v) async { fontSize=v; await (await SharedPreferences.getInstance()).setDouble('font_size',v); notifyListeners(); }
  Future<void> setFont(String v) async { typingFont=v; await (await SharedPreferences.getInstance()).setString('typing_font',v); notifyListeners(); }
  Future<void> setUiFont(String v) async { uiFont=v; await (await SharedPreferences.getInstance()).setString('ui_font',v); notifyListeners(); }
  Future<void> setSound(bool v) async { soundEnabled=v; await (await SharedPreferences.getInstance()).setBool('sound_enabled',v); notifyListeners(); }
  Future<void> setPunctuation(bool v) async { punctuationEnabled=v; await (await SharedPreferences.getInstance()).setBool('punctuation_enabled',v); notifyListeners(); }
  Future<void> setNumbers(bool v) async { numbersEnabled=v; await (await SharedPreferences.getInstance()).setBool('numbers_enabled',v); notifyListeners(); }
  Future<void> setLiveStats(bool v) async { liveStatsEnabled=v; await (await SharedPreferences.getInstance()).setBool('live_stats_enabled',v); notifyListeners(); }
  Future<void> setSmoothScroll(bool v) async { smoothScrollEnabled=v; await (await SharedPreferences.getInstance()).setBool('smooth_scroll_enabled',v); notifyListeners(); }
  Future<void> setCaretAnimation(bool v) async { caretAnimationEnabled=v; await (await SharedPreferences.getInstance()).setBool('caret_animation_enabled',v); notifyListeners(); }
  Future<void> setKeyboardLayout(String v) async { keyboardLayout=v; await (await SharedPreferences.getInstance()).setString('keyboard_layout',v); notifyListeners(); }
  Future<void> setProfileName(String v) async {
    final name=v.trim(); if(name.isEmpty||name==profileName||profiles.contains(name))return;
    final prefs=await SharedPreferences.getInstance();
    final oldKey=_activeHistoryKey; final oldName=profileName; final data=prefs.getString(oldKey);
    profiles[profiles.indexOf(oldName)]=name; profileName=name;
    if(data!=null){await prefs.setString(_activeHistoryKey,data);await prefs.remove(oldKey);}
    await prefs.setString(_activeHistoryKey,jsonEncode(history.map((e)=>e.toJson()).toList()));
    await prefs.setStringList('local_profiles',profiles);await prefs.setString('profile_name',profileName);notifyListeners();
  }
  Future<void> createProfile(String name) async {
    final clean=name.trim();if(clean.isEmpty||profiles.contains(clean))return;
    profiles=[...profiles,clean];profileName=clean;history.clear();
    final prefs=await SharedPreferences.getInstance();await prefs.setStringList('local_profiles',profiles);await prefs.setString('profile_name',profileName);await _saveHistory();notifyListeners();
  }
  Future<void> switchProfile(String name) async {
    if(!profiles.contains(name)||name==profileName)return;
    profileName=name;history.clear();final prefs=await SharedPreferences.getInstance();await prefs.setString('profile_name',name);
    final raw=prefs.getString(_activeHistoryKey) ?? (name=='Drew' ? prefs.getString(_historyKey) ?? prefs.getString(_legacyHistoryKey) : null);if(raw!=null){try{history.addAll((jsonDecode(raw) as List).map((e)=>TypingResult.fromJson(Map<String,dynamic>.from(e as Map))));}catch(_){history.clear();}}
    history.sort((a,b)=>b.date.compareTo(a.date));notifyListeners();
  }
  Future<void> deleteProfile(String name) async {
    if(profiles.length<=1||!profiles.contains(name))return;
    final prefs=await SharedPreferences.getInstance();final key='typing_history_profile_${Uri.encodeComponent(name)}';await prefs.remove(key);profiles.remove(name);await prefs.setStringList('local_profiles',profiles);
    if(profileName==name){profileName=profiles.first;await prefs.setString('profile_name',profileName);history.clear();final raw=prefs.getString(_activeHistoryKey) ?? (profileName=='Drew' ? prefs.getString(_historyKey) ?? prefs.getString(_legacyHistoryKey) : null);if(raw!=null){try{history.addAll((jsonDecode(raw) as List).map((e)=>TypingResult.fromJson(Map<String,dynamic>.from(e as Map))));}catch(_){history.clear();}}}
    notifyListeners();
  }

  double get averageWpm => history.isEmpty ? 0 : history.map((e)=>e.wpm).reduce((a,b)=>a+b)/history.length;
  double get averageAccuracy => history.isEmpty ? 0 : history.map((e)=>e.accuracy).reduce((a,b)=>a+b)/history.length;
  double get bestWpm => history.isEmpty ? 0 : history.map((e)=>e.wpm).reduce((a,b)=>a>b?a:b);
  double get bestAccuracy => history.isEmpty ? 0 : history.map((e)=>e.accuracy).reduce((a,b)=>a>b?a:b);
  int get totalWords => history.fold(0, (sum, r) => sum + r.wordsTyped);
  DateTime _day(DateTime d) => DateTime(d.year,d.month,d.day);
  List<TypingResult> get todayResults => history.where((r)=>_day(r.date)==_day(DateTime.now())).toList();
  int get minutesToday => todayResults.fold(0,(sum,r)=>sum+r.durationSeconds) ~/ 60;
  int get wordsToday => todayResults.fold(0,(sum,r)=>sum+r.wordsTyped);
  double get dailyGoalProgress => (minutesToday/dailyGoal).clamp(0.0,1.0).toDouble();
  int get currentStreak {
    if (history.isEmpty) return 0;
    final days=history.map((r)=>_day(r.date)).toSet();
    var cursor=_day(DateTime.now());
    if (!days.contains(cursor)) cursor=cursor.subtract(const Duration(days:1));
    var count=0;
    while(days.contains(cursor)){count++;cursor=cursor.subtract(const Duration(days:1));}
    return count;
  }
  int get longestStreak {
    final days=history.map((r)=>_day(r.date)).toSet().toList()..sort();
    var best=0, run=0;
    DateTime? previous;
    for(final d in days){if(previous!=null && d.difference(previous).inDays==1){run++;}else{run=1;} if(run>best)best=run; previous=d;}
    return best;
  }
  int get weeklyTests => history.where((r)=>DateTime.now().difference(r.date).inDays<7).length;
  double get weeklyGoalProgress => (weeklyTests/weeklyGoalTests).clamp(0.0,1.0).toDouble();
  List<TypingResult> recentDays(int days) => history.where((r)=>DateTime.now().difference(r.date).inDays<days).toList();
}
