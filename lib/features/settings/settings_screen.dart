import 'package:easy_localization/easy_localization.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/widgets/ui.dart';

const _uiFonts = [
  'DM Sans',
  'Manrope',
  'Space Grotesk',
  'Plus Jakarta Sans',
  'Outfit',
  'Nunito Sans',
];
const _typingFonts = [
  'Roboto Mono',
  'Inconsolata',
  'DM Mono',
  'Space Mono',
  'Source Code Pro',
  'Fira Code',
];
const _languages = [
  Locale('en'),
  Locale('zh'),
  Locale('ar'),
  Locale('hi'),
  Locale('tn'),
];
const _languageNames = {
  'en': 'English',
  'zh': 'Mandarin',
  'ar': 'Arabic',
  'hi': 'Hindi',
  'tn': 'Setswana',
};
const _languageFlags = {
  'en': 'GB',
  'zh': 'CN',
  'ar': 'SA',
  'hi': 'IN',
  'tn': 'BW',
};

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  Future<void> _editProfile(BuildContext context) async {
    final controller = TextEditingController(text: appStore.profileName);
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Local profile'.tr()),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Display name'.tr(),
            hintText: 'Your name'.tr(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text('Save'.tr()),
          ),
        ],
      ),
    );
    if (value != null && value.isNotEmpty) appStore.setProfileName(value);
    controller.dispose();
  }

  Future<void> _addProfile(BuildContext context) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Create local profile'.tr()),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: 'Profile name'.tr()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text('Create'.tr()),
          ),
        ],
      ),
    );
    if (value != null && value.isNotEmpty) {
      if (appStore.profiles.contains(value)) {
        if (context.mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('A profile with that name already exists.'.tr()),
            ),
          );
      } else {
        await appStore.createProfile(value);
      }
    }
    controller.dispose();
  }

  Future<void> _deleteProfile(BuildContext context) async {
    if (appStore.profiles.length <= 1) return;
    final name = appStore.profileName;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete this profile?'.tr()),
        content: Text(
          'The local history for "$name" will be deleted permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete'.tr()),
          ),
        ],
      ),
    );
    if (yes == true) await appStore.deleteProfile(name);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: appStore,
    builder: (context, _) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(30, 28, 30, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            'Settings',
            'Tune your workspace, typing experience and local preferences.',
          ),
          SectionCard(
            title: 'Appearance',
            subtitle: 'Set the visual character of your workspace',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Dark appearance'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  subtitle: Text(
                    'Use the dark-first DREW theme'.tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 11),
                  ),
                  value: appStore.isDark,
                  onChanged: appStore.setDark,
                ),
                const Divider(height: 24),
                _settingRow(
                  'Interface font',
                  'Google Fonts · used throughout the app',
                  DropdownButton<String>(
                    value: appStore.uiFont,
                    items: _uiFonts
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) appStore.setUiFont(v);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                _settingRow(
                  'Typing font',
                  'Google Fonts · used in the typing workspace',
                  DropdownButton<String>(
                    value: appStore.typingFont,
                    items: _typingFonts
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) appStore.setFont(v);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Typing font size'.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Adjust the passage and input size'.tr(),
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${appStore.fontSize.round()} px',
                      style: const TextStyle(
                        color: AppTheme.accentBright,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: appStore.fontSize,
                  min: 17,
                  max: 34,
                  divisions: 17,
                  label: appStore.fontSize.round().toString(),
                  onChanged: appStore.setFontSize,
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          SectionCard(
            title: 'Typing preferences',
            subtitle: 'Control the way your tests behave',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Punctuation'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  subtitle: Text(
                    'Include commas, periods and symbols in generated passages'
                        .tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                  value: appStore.punctuationEnabled,
                  onChanged: appStore.setPunctuation,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Numbers'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  subtitle: Text(
                    'Include digits in generated passages'.tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                  value: appStore.numbersEnabled,
                  onChanged: appStore.setNumbers,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Live statistics'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  subtitle: Text(
                    'Show WPM and accuracy while typing'.tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                  value: appStore.liveStatsEnabled,
                  onChanged: appStore.setLiveStats,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Smooth scrolling'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  subtitle: Text(
                    'Keep the active passage position in view'.tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                  value: appStore.smoothScrollEnabled,
                  onChanged: appStore.setSmoothScroll,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Active character highlight'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  subtitle: Text(
                    'Highlight the next character in the passage'.tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                  value: appStore.caretAnimationEnabled,
                  onChanged: appStore.setCaretAnimation,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Sound effects'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  subtitle: Text(
                    'Enable typing feedback sounds'.tr(),
                    style: TextStyle(color: AppTheme.muted, fontSize: 10),
                  ),
                  value: appStore.soundEnabled,
                  onChanged: appStore.setSound,
                ),
                const Divider(height: 22),
                _settingRow(
                  'Keyboard layout',
                  'Used to arrange the analytics keyboard heatmap',
                  DropdownButton<String>(
                    value: appStore.keyboardLayout,
                    items: const ['QWERTY', 'AZERTY', 'Dvorak', 'Colemak']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) appStore.setKeyboardLayout(v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          SectionCard(
            title: 'Goals & profiles',
            child: Column(
              children: [
                _settingRow(
                  'Daily practice goal',
                  'Target minutes of typing per day',
                  DropdownButton<int>(
                    value: appStore.dailyGoal,
                    items: const [5, 10, 15, 20, 30, 45, 60]
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text('$v minutes'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) appStore.setGoal(v);
                    },
                  ),
                ),
                const Divider(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active local profile'.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Each profile keeps a separate typing history'.tr(),
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DropdownButton<String>(
                      value: appStore.profileName,
                      items: appStore.profiles
                          .map(
                            (p) => DropdownMenuItem(value: p, child: Text(p)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) appStore.switchProfile(v);
                      },
                    ),
                  ],
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _addProfile(context),
                      icon: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 16,
                      ),
                      label: Text('Add profile'.tr()),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _editProfile(context),
                      child: Text('Rename'.tr()),
                    ),
                    if (appStore.profiles.length > 1)
                      IconButton(
                        tooltip: 'Delete active profile'.tr(),
                        onPressed: () => _deleteProfile(context),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppTheme.danger,
                          size: 18,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          SectionCard(
            title: 'Language',
            subtitle: 'Choose the language used by the interface',
            child: DropdownButtonFormField<Locale>(
              value: _languages.firstWhere(
                (l) => l.languageCode == context.locale.languageCode,
                orElse: () => const Locale('en'),
              ),
              decoration: InputDecoration(
                labelText: 'Application language'.tr(),
              ),
              items: _languages
                  .map(
                    (l) => DropdownMenuItem(
                      value: l,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CountryFlag.fromCountryCode(
                            _languageFlags[l.languageCode]!,
                          ),
                          const SizedBox(width: 9),
                          Text(_languageNames[l.languageCode]!),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (l) {
                if (l != null) context.setLocale(l);
              },
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Drews Typing Speed Tester · Local-first desktop edition'.tr(),
            style: TextStyle(color: AppTheme.muted, fontSize: 10),
          ),
        ],
      ),
    ),
  );
}

Widget _settingRow(String title, String subtitle, Widget control) => Row(
  children: [
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.tr(),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
          Text(
            subtitle.tr(),
            style: const TextStyle(color: AppTheme.muted, fontSize: 10),
          ),
        ],
      ),
    ),
    control,
  ],
);
