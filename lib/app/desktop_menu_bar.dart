import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drews_desktop_menu/drews_desktop_menu.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import '../core/services/app_store.dart';
import 'theme/app_theme.dart';

const String dtstAppVersion = '1.0.0';
const String _updatesPage =
    'https://github.com/kutlwano-drew/linux_gui_project/tree/main/app_updates/drews%20typing%20speed%20test';
const String _apiUpdates =
    'https://api.github.com/repos/kutlwano-drew/linux_gui_project/contents/app_updates/drews%20typing%20speed%20test';
const String _rawUpdates =
    'https://raw.githubusercontent.com/kutlwano-drew/linux_gui_project/main/app_updates/drews%20typing%20speed%20test';

class DrewsDesktopMenuBar extends StatefulWidget {
  const DrewsDesktopMenuBar({super.key, required this.store});
  final AppStore store;
  @override
  State<DrewsDesktopMenuBar> createState() => _DrewsDesktopMenuBarState();
}

class _DrewsDesktopMenuBarState extends State<DrewsDesktopMenuBar> {
  final ValueNotifier<double?> _downloadProgress = ValueNotifier<double?>(null);
  final ValueNotifier<bool> _downloadVisible = ValueNotifier<bool>(false);
  OverlayEntry? _progressEntry;
  String? _downloadName;
  bool _checking = false;

  static const _languages = <(String, String, String)>[
    ('en', 'GB', 'English'),
    ('zh', 'CN', 'Mandarin'),
    ('ar', 'SA', 'Arabic'),
    ('hi', 'IN', 'Hindi'),
    ('tn', 'BW', 'Setswana'),
  ];

  @override
  void dispose() {
    _progressEntry?.remove();
    _downloadProgress.dispose();
    _downloadVisible.dispose();
    super.dispose();
  }

  DesktopMenuTheme get _menuTheme => DesktopMenuTheme(
    appBar: DesktopAppBarStyle(
      height: 36,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      borderColor: Theme.of(context).dividerColor.withOpacity(.7),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      itemSpacing: 5,
    ),
    menu: DesktopMenuStyle(
      width: 244,
      backgroundColor: const Color(0xFF171720),
      foregroundColor: Colors.white,
      hoverColor: Colors.white.withOpacity(.10),
      borderColor: Colors.white.withOpacity(.14),
      textStyle: const TextStyle(fontSize: 12.5, color: Colors.white),
      itemPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    ),
    triggerTextStyle: TextStyle(
      color: Theme.of(context).colorScheme.onSurface,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
  );

  @override
  Widget build(BuildContext context) => DesktopAppBar(
    style: _menuTheme,
    interactionMode: DesktopMenuInteractionMode.hover,
    children: [
      DesktopAppBarMenu(
        label: 'File'.tr(),
        children: [
          DesktopMenuItem(
            label: 'New typing test'.tr(),
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.go('/typing'),
          ),
          DesktopMenuItem(
            label: 'Export test history (CSV)'.tr(),
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => context.go('/history'),
          ),
          const DesktopMenuDivider(),
          DesktopMenuItem(
            label: 'Quit'.tr(),
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _confirmQuit(),
          ),
        ],
      ),
      DesktopAppBarMenu(
        label: 'Edit'.tr(),
        children: [
          DesktopMenuItem(
            label: 'Settings'.tr(),
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.go('/settings'),
          ),
          DesktopSubmenu(
            label: 'Language'.tr(),
            icon: const Icon(Icons.translate_rounded),
            children: [
              for (final item in _languages)
                DesktopMenuItem(
                  label: item.$3,
                  icon: CountryFlag.fromCountryCode(item.$2),
                  trailing: context.locale.languageCode == item.$1
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Color(0xFF8D7BFF),
                        )
                      : null,
                  onPressed: () => _setLanguage(item.$1),
                ),
            ],
          ),
        ],
      ),
      DesktopAppBarMenu(
        label: 'View'.tr(),
        children: [
          DesktopMenuItem(
            label:
                (widget.store.isDark
                        ? 'Switch to light theme'
                        : 'Switch to dark theme')
                    .tr(),
            icon: Icon(
              widget.store.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => widget.store.setDark(!widget.store.isDark),
          ),
          DesktopMenuItem(
            label: 'Dashboard'.tr(),
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => context.go('/'),
          ),
          DesktopMenuItem(
            label: 'Typing test'.tr(),
            icon: const Icon(Icons.keyboard_rounded),
            onPressed: () => context.go('/typing'),
          ),
          DesktopMenuItem(
            label: 'Practice & lessons'.tr(),
            icon: const Icon(Icons.school_outlined),
            onPressed: () => context.go('/practice'),
          ),
          DesktopMenuItem(
            label: 'Statistics & analytics'.tr(),
            icon: const Icon(Icons.insights_outlined),
            onPressed: () => context.go('/analytics'),
          ),
          DesktopMenuItem(
            label: 'Test history'.tr(),
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.go('/history'),
          ),
        ],
      ),
      DesktopAppBarMenu(
        label: 'About'.tr(),
        children: [
          DesktopSubmenu(
            label: 'About app'.tr(),
            icon: const Icon(Icons.info_outline_rounded),
            children: [
              DesktopMenuItem(
                label: 'View README'.tr(),
                onPressed: () =>
                    _showAssetDocument('README', 'assets/docs/readme.md'),
              ),
            ],
          ),
          DesktopSubmenu(
            label: 'Developer'.tr(),
            icon: const Icon(Icons.person_outline_rounded),
            children: [
              DesktopMenuItem(
                label: 'GitHub'.tr(),
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: () => _openUrl('https://github.com/kutlwano-drew'),
              ),
              DesktopMenuItem(
                label: 'X.com'.tr(),
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: () => _openUrl('https://x.com/kutlwano_drew'),
              ),
            ],
          ),
          DesktopSubmenu(
            label: 'License'.tr(),
            icon: const Icon(Icons.description_outlined),
            children: [
              DesktopMenuItem(
                label: 'View license'.tr(),
                onPressed: () =>
                    _showAssetDocument('License', 'assets/docs/license.md'),
              ),
            ],
          ),
          DesktopSubmenu(
            label: "What's new".tr(),
            icon: const Icon(Icons.new_releases_outlined),
            children: [
              DesktopMenuItem(
                label: "View what's new".tr(),
                onPressed: () => _showAssetDocument(
                  "What's new",
                  'assets/docs/whats_new.md',
                ),
              ),
            ],
          ),
          DesktopSubmenu(
            label: 'Linux GUI Project'.tr(),
            icon: const Icon(Icons.desktop_windows_outlined),
            children: [
              DesktopMenuItem(
                label: 'View website'.tr(),
                onPressed: () => _openUrl('https://lgui.web.app'),
              ),
              DesktopMenuItem(
                label: 'GitHub'.tr(),
                onPressed: () => _openUrl(
                  'https://github.com/kutlwano-drew/linux_gui_project',
                ),
              ),
              DesktopMenuItem(
                label: 'YouTube'.tr(),
                onPressed: () =>
                    _openUrl('https://www.youtube.com/@linuxguiproject'),
              ),
            ],
          ),
          const DesktopMenuDivider(),
          DesktopSubmenu(
            label: 'Update'.tr(),
            icon: const Icon(Icons.system_update_alt_rounded),
            children: [
              DesktopMenuItem(
                label: 'Check for updates…'.tr(),
                onPressed: _checkForUpdates,
              ),
            ],
          ),
        ],
      ),
      DesktopAppBarMenu(
        label: 'Support'.tr(),
        children: [
          DesktopMenuItem(
            label: 'Support on Ko-fi'.tr(),
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => _openUrl('https://ko-fi.com/kutlwanodrew'),
          ),
        ],
      ),
    ],
    trailing: [
      ValueListenableBuilder<bool>(
        valueListenable: _downloadVisible,
        builder: (context, visible, _) => visible
            ? ValueListenableBuilder<double?>(
                valueListenable: _downloadProgress,
                builder: (context, progress, _) => Tooltip(
                  message: 'Download progress',
                  child: InkWell(
                    onTap: () => _showDownloadProgress(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.download_rounded, size: 17),
                          const SizedBox(width: 5),
                          Text(
                            progress == null
                                ? 'Ready'.tr()
                                : '${(progress * 100).round()}%',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    ],
  );

  Future<void> _setLanguage(String code) async {
    final locale = Locale(code);
    await context.setLocale(locale);
    await widget.store.markLanguageSelected();
  }

  Future<void> _confirmQuit() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Quit Drews Typing Speed Tester?'.tr()),
        content: Text('Any completed test is already saved locally.'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Quit'.tr()),
          ),
        ],
      ),
    );
    if (yes == true) exit(0);
  }

  Future<void> _openUrl(String url) async {
    try {
      if (Platform.isLinux) {
        await Process.start('xdg-open', [url]);
      } else if (Platform.isMacOS) {
        await Process.start('open', [url]);
      } else if (Platform.isWindows) {
        await Process.start('cmd', ['/c', 'start', '', url], runInShell: true);
      } else {
        await Clipboard.setData(ClipboardData(text: url));
        if (mounted) _message('Link copied to clipboard.');
      }
    } catch (e) {
      if (mounted) _message('Could not open link: $e');
    }
  }

  Future<void> _showAssetDocument(String title, String asset) async {
    try {
      final content = await rootBundle.loadString(asset);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: const Color(0xFF15151D),
          insetPadding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(ctx).width * .10,
            vertical: MediaQuery.sizeOf(ctx).height * .10,
          ),
          child: SizedBox(
            width: MediaQuery.sizeOf(ctx).width * .80,
            height: MediaQuery.sizeOf(ctx).height * .80,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Colors.white24),
                Expanded(
                  child: Markdown(
                    data: content,
                    selectable: true,
                    padding: const EdgeInsets.all(24),
                    styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(ctx))
                        .copyWith(
                          p: const TextStyle(
                            color: Colors.white70,
                            height: 1.65,
                            fontSize: 13,
                          ),
                          h1: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                          h2: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                          h3: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                          code: const TextStyle(
                            color: Color(0xFFFFB86B),
                            backgroundColor: Color(0xFF242430),
                          ),
                          blockquote: const TextStyle(color: Colors.white70),
                          listBullet: const TextStyle(color: Color(0xFF9B8BFF)),
                          a: const TextStyle(color: Color(0xFF9B8BFF)),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted)
        _message(
          'Could not load $title. Make sure $asset is listed in pubspec.yaml.',
        );
    }
  }

  Future<dynamic> _getJson(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'DrewsTypingSpeedTester',
      );
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300)
        throw HttpException('GitHub returned ${response.statusCode}');
      final value = jsonDecode(body);
      if (value is Map<String, dynamic> || value is List) return value;
      throw const FormatException('Unexpected GitHub response');
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _getText(String url) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'DrewsTypingSpeedTester');
      final res = await req.close();
      if (res.statusCode < 200 || res.statusCode >= 300)
        throw HttpException('HTTP ${res.statusCode}');
      return await utf8.decoder.bind(res).join();
    } finally {
      client.close(force: true);
    }
  }

  List<int> _version(String value) => RegExp(
    r'\d+',
  ).allMatches(value).map((m) => int.parse(m.group(0)!)).toList();
  int _compareVersions(String a, String b) {
    final x = _version(a), y = _version(b);
    for (var i = 0; i < 3; i++) {
      final xv = i < x.length ? x[i] : 0, yv = i < y.length ? y[i] : 0;
      if (xv != yv) return xv.compareTo(yv);
    }
    return 0;
  }

  Future<void> _checkForUpdates() async {
    if (_checking) return;
    setState(() => _checking = true);
    await _openUrl(_updatesPage);
    try {
      final listing = await _getJson(_apiUpdates);
      final entries = listing is List ? listing : <dynamic>[];
      final versions = <String>[];
      for (final item in entries) {
        if (item is Map && item['type'] == 'dir') {
          final name = '${item['name']}';
          if (RegExp(r'^v?\d+(\.\d+){1,3}$').hasMatch(name)) versions.add(name);
        }
      }
      if (versions.isEmpty) {
        if (mounted)
          _message('Could not find version folders in the update directory.');
        return;
      }
      versions.sort((a, b) => _compareVersions(a, b));
      final latest = versions.last.replaceFirst(RegExp(r'^v'), '');
      if (_compareVersions(latest, dtstAppVersion) <= 0) {
        if (mounted) _message('You are up to date · v$dtstAppVersion');
        return;
      }
      final releaseBase = '$_rawUpdates/${versions.last}';
      String whatsNew;
      try {
        whatsNew = await _getText('$releaseBase/whatsnew.md');
      } catch (_) {
        try {
          whatsNew = await _getText('$releaseBase/whats_new.md');
        } catch (_) {
          whatsNew = await _getText('$releaseBase/what_new.md');
        }
      }
      if (!mounted) return;
      await _showUpdateAvailable(latest, releaseBase, whatsNew);
    } catch (e) {
      if (mounted) _message('Update check failed: $e');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _showUpdateAvailable(
    String version,
    String releaseBase,
    String whatsNew,
  ) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(.6),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black.withOpacity(.94),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Colors.white24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.system_update_alt_rounded, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Update available'.tr(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Drews Typing Speed Tester v$version is available. You are currently using v$dtstAppVersion.',
                style: const TextStyle(color: Colors.white, height: 1.5),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 230),
                child: SingleChildScrollView(
                  child: _markdownBody(whatsNew, compact: true),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _updateButton(
                      'Cancel',
                      Colors.redAccent,
                      () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _updateButton(
                      'Release info',
                      Colors.white,
                      () async {
                        Navigator.pop(ctx);
                        await _showRemoteDocument(
                          'Release information',
                          '$releaseBase/release.md',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _updateButton('Download', Colors.white, () async {
                      Navigator.pop(ctx);
                      await _showDownloadChoices(version, releaseBase);
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _updateButton(String label, Color color, VoidCallback action) =>
      OutlinedButton(
        onPressed: action,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: const BorderSide(color: Colors.white70),
          backgroundColor: Colors.white.withOpacity(.07),
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        ),
      );

  Future<void> _showRemoteDocument(String title, String url) async {
    try {
      final text = await _getText(url);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierColor: Colors.black.withOpacity(.6),
        builder: (ctx) => Dialog(
          backgroundColor: const Color(0xFF15151D),
          insetPadding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(ctx).width * .10,
            vertical: MediaQuery.sizeOf(ctx).height * .10,
          ),
          child: SizedBox(
            width: MediaQuery.sizeOf(ctx).width * .80,
            height: MediaQuery.sizeOf(ctx).height * .80,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                Expanded(child: _markdownBody(text)),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) _message('Unable to load release information: $e');
    }
  }

  String get _platformName {
    if (Platform.isLinux) return 'Linux';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return 'This platform';
  }

  Future<void> _showDownloadChoices(String version, String base) async {
    String downloads;

    try {
      downloads = await _getText('$base/downloads.md');
    } catch (_) {
      if (mounted) {
        _message('The release does not include downloads.md yet.');
      }
      return;
    }

    final links = <String, String>{};
    String? current;

    for (final line in downloads.split('\n')) {
      final heading = RegExp(r'^\s*###\s+([\w_]+)').firstMatch(line);
      if (heading != null) {
        current = heading.group(1);
        continue;
      }

      final uri = RegExp(r'https?://\S+').firstMatch(line);
      if (uri != null && current != null) {
        links[current] = uri.group(0)!;
      }
    }

    // Prefer the standard desktop package first. Other formats remain
    // available in the "Other downloads" section.
    final keys = Platform.isLinux
        ? ['linux_x64', 'linux_amd64', 'linux_arm64']
        : Platform.isWindows
        ? ['windows_x64', 'windows_arm64']
        : Platform.isMacOS
        ? ['macos_x64', 'macos_universal', 'macos_arm64']
        : Platform.isAndroid
        ? ['android', 'android_apk']
        : Platform.isIOS
        ? ['ios', 'ios_ipa']
        : <String>[];

    final platformLinks = <String, String>{};
    for (final key in keys) {
      final url = links[key];
      if (url != null) {
        platformLinks[key] = url;
      }
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Download v$version'),
        content: SizedBox(
          width: 430,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recommended for $_platformName'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                if (platformLinks.isEmpty)
                  Text(
                    'No platform-specific download link was found in downloads.md.'
                        .tr(),
                  ),
                for (final entry in platformLinks.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.recommend_outlined),
                    title: Text(entry.key.replaceAll('_', ' ').toUpperCase()),
                    subtitle: Text('Recommended'.tr()),
                    onTap: () {
                      Navigator.pop(ctx);
                      _download(entry.value, '${entry.key} installer');
                    },
                  ),
                const Divider(),
                Text(
                  'Other downloads'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                for (final entry in links.entries.where(
                  (entry) => !platformLinks.containsKey(entry.key),
                ))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.download_outlined),
                    title: Text(entry.key.replaceAll('_', ' ').toUpperCase()),
                    onTap: () {
                      Navigator.pop(ctx);
                      _download(entry.value, '${entry.key} installer');
                    },
                  ),
                const SizedBox(height: 4),
                Text(
                  'Only links published in the release downloads.md are shown.'
                      .tr(),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close'.tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _download(String url, String name) async {
    final lowerUrl = url.toLowerCase();
    if (lowerUrl.contains('snapcraft.io') ||
        lowerUrl.contains('play.google.com') ||
        lowerUrl.contains('apps.apple.com')) {
      await _openUrl(url);
      return;
    }
    try {
      final uri = Uri.parse(url);
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 20);
      final request = await client.getUrl(uri);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'DrewsTypingSpeedTester',
      );
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300)
        throw HttpException('Download failed (${response.statusCode})');
      final total = response.contentLength;
      final fileName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : 'drews-typing-update';
      final directory = await Directory.systemTemp.createTemp('dtst-update-');
      final file = File('${directory.path}/$fileName');
      final sink = file.openWrite();
      var received = 0;
      _downloadName = name;
      _downloadVisible.value = true;
      _downloadProgress.value = 0;
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0)
          _downloadProgress.value = (received / total).clamp(0, 1).toDouble();
      }
      await sink.flush();
      await sink.close();
      client.close(force: true);
      _downloadProgress.value = 1;
      if (!mounted) return;
      final launched = await _launchInstaller(file.path);
      if (!mounted) return;
      if (!launched) {
        _message(
          'Downloaded, but the system could not open the installer. File: ${file.path}',
        );
        return;
      }
      final close = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text('Installer opened'.tr()),
          content: Text(
            'The installer has been handed to your system. Close the app to complete the update.'
                .tr(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Close and update'.tr()),
            ),
          ],
        ),
      );
      if (close == true) exit(0);
    } catch (e) {
      if (mounted) _message('Download failed: $e');
    }
  }

  Future<bool> _launchInstaller(String path) async {
    try {
      if (Platform.isLinux) {
        final lower = path.toLowerCase();
        if (lower.endsWith('.appimage')) {
          await Process.run('chmod', ['+x', path]);
          await Process.start(path, [], mode: ProcessStartMode.detached);
        } else {
          await Process.start('xdg-open', [
            path,
          ], mode: ProcessStartMode.detached);
        }
      } else if (Platform.isMacOS) {
        await Process.start('open', [path], mode: ProcessStartMode.detached);
      } else if (Platform.isWindows) {
        await Process.start(
          'cmd',
          ['/c', 'start', '', path],
          runInShell: true,
          mode: ProcessStartMode.detached,
        );
      } else {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Widget _markdownBody(String source, {bool compact = false}) {
    final base = MarkdownStyleSheet.fromTheme(Theme.of(context));
    return Markdown(
      data: source,
      selectable: true,
      shrinkWrap: compact,
      padding: compact ? EdgeInsets.zero : const EdgeInsets.all(22),
      styleSheet: base.copyWith(
        p: TextStyle(
          color: Colors.white70,
          height: 1.55,
          fontSize: compact ? 11 : 13,
        ),
        h1: TextStyle(
          color: Colors.white,
          fontSize: compact ? 15 : 22,
          fontWeight: FontWeight.w800,
        ),
        h2: TextStyle(
          color: Colors.white,
          fontSize: compact ? 13 : 18,
          fontWeight: FontWeight.w800,
        ),
        h3: TextStyle(
          color: Colors.white,
          fontSize: compact ? 12 : 15,
          fontWeight: FontWeight.w800,
        ),
        listBullet: const TextStyle(color: Color(0xFF9B8BFF)),
        a: const TextStyle(color: Color(0xFF9B8BFF)),
        code: const TextStyle(
          color: Color(0xFFFFB86B),
          backgroundColor: Color(0xFF242430),
        ),
      ),
    );
  }

  void _showDownloadProgress() {
    if (!mounted) return;
    if (_progressEntry != null) {
      _dismissDownloadProgress();
      return;
    }
    _progressEntry = OverlayEntry(
      builder: (overlayContext) => Positioned(
        top: 42,
        right: 16,
        width: 320,
        child: Material(
          color: Colors.transparent,
          child: Card(
            elevation: 14,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.download_rounded, size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          (_downloadName ?? 'Download').tr(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Dismiss'.tr(),
                        onPressed: _dismissDownloadProgress,
                        icon: const Icon(Icons.close_rounded, size: 17),
                      ),
                    ],
                  ),
                  ValueListenableBuilder<double?>(
                    valueListenable: _downloadProgress,
                    builder: (context, progress, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(value: progress),
                        const SizedBox(height: 8),
                        Text(
                          progress == null
                              ? 'Preparing…'
                              : progress >= 1
                              ? 'Download complete'
                              : '${(progress * 100).round()}% complete',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_progressEntry!);
  }

  void _dismissDownloadProgress() {
    _progressEntry?.remove();
    _progressEntry = null;
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message.tr())));
  }
}
