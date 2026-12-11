import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:aura_icon/aura_icon.dart';

import 'theme/app_theme.dart';
import 'desktop_menu_bar.dart';
import '../core/services/app_store.dart';

class AppShell extends StatefulWidget {
  final Widget child;
  final AppStore store;

  const AppShell({super.key, required this.child, required this.store});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool collapsed = false;

  static const _items = <(String, String, IconData)>[
    ('/', 'Dashboard', Icons.grid_view_rounded),
    ('/typing', 'Typing test', Icons.keyboard_rounded),
    ('/practice', 'Practice & lessons', Icons.school_rounded),
    ('/analytics', 'Analytics', Icons.insights_rounded),
    ('/challenges', 'Challenges', Icons.emoji_events_rounded),
    ('/goals', 'Goals', Icons.flag_rounded),
    ('/history', 'Test history', Icons.history_rounded),
    ('/settings', 'Settings', Icons.tune_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 980;

    final rail = collapsed || compact;

    final dark = Theme.of(context).brightness == Brightness.dark;
    final sidebarSurface = Theme.of(context).colorScheme.surface;
    final pageBackground = Theme.of(context).scaffoldBackgroundColor;
    final lineColor = Theme.of(context).dividerColor;

    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: rail ? 78 : 248,
            decoration: BoxDecoration(
              color: sidebarSurface,
              border: Border(right: BorderSide(color: lineColor)),
            ),

            // Use the actual animated width to decide when labels appear.
            // This prevents a RenderFlex overflow during the transition.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final showExpandedContent = constraints.maxWidth >= 200;

                final currentRail = !showExpandedContent;

                return ClipRect(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          currentRail ? 0 : 22,
                          24,
                          currentRail ? 0 : 16,
                          30,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: currentRail
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          children: [
                            const AuraIcon(
                              shape: AuraShape.square,
                              size: 30,
                              radius: 30,
                              colors: [
                                Colors.red,
                                Colors.orange,
                                Colors.deepOrange,
                              ],
                            ),
                            if (showExpandedContent) ...[
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'DREWs',
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 2.1,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'TYPING SPEED TESTER',
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      style: TextStyle(
                                        color: AppTheme.muted,
                                        fontSize: 8,
                                        letterSpacing: 1.7,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      if (showExpandedContent)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(23, 0, 0, 12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'WORKSPACE',
                              style: TextStyle(
                                color: AppTheme.muted,
                                fontSize: 9,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),

                      for (final item in _items)
                        _nav(
                          context,
                          item.$1,
                          item.$2,
                          item.$3,
                          path == item.$1,
                          currentRail,
                        ),

                      const Spacer(),

                      if (showExpandedContent)
                        Container(
                          margin: const EdgeInsets.all(14),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: dark
                                ? AppTheme.surfaceRaised
                                : const Color(0xFFF1F2F8),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: lineColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.wifi_off_rounded,
                                size: 15,
                                color: AppTheme.cyan,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Your data stays on this device',
                                  style: TextStyle(
                                    color: AppTheme.muted,
                                    fontSize: 10,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (!compact)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: IconButton(
                            tooltip: rail
                                ? 'Expand sidebar'
                                : 'Collapse sidebar',
                            onPressed: () {
                              setState(() {
                                collapsed = !collapsed;
                              });
                            },
                            icon: Icon(
                              rail
                                  ? Icons.chevron_right_rounded
                                  : Icons.chevron_left_rounded,
                              color: AppTheme.muted,
                            ),
                          ),
                        ),

                      const SizedBox(height: 8),
                    ],
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: Column(
              children: [
                DrewsDesktopMenuBar(store: widget.store),

                Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    color: pageBackground,
                    border: Border(bottom: BorderSide(color: lineColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _items
                              .firstWhere(
                                (e) => e.$1 == path,
                                orElse: () => _items.first,
                              )
                              .$2
                              .tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.2,
                          ),
                        ),
                      ),

                      const Icon(Icons.circle, size: 7, color: AppTheme.cyan),
                      const SizedBox(width: 8),

                      Text(
                        'OFFLINE READY'.tr(),
                        maxLines: 1,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 9,
                          letterSpacing: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(width: 20),

                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: dark
                              ? AppTheme.surfaceRaised
                              : const Color(0xFFF1F2F8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: lineColor),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: AppTheme.accentBright,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nav(
    BuildContext context,
    String route,
    String title,
    IconData icon,
    bool active,
    bool rail,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Tooltip(
        message: rail ? title.tr() : '',
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(route),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 46,
            padding: EdgeInsets.symmetric(horizontal: rail ? 0 : 13),
            decoration: BoxDecoration(
              color: active
                  ? AppTheme.accent.withOpacity(.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: active
                    ? AppTheme.accent.withOpacity(.18)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: rail
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: active ? AppTheme.accentBright : AppTheme.muted,
                ),

                if (!rail) ...[
                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      title.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active
                            ? (Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : const Color(0xFF24243A))
                            : AppTheme.muted,
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),

                  if (active)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppTheme.cyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
