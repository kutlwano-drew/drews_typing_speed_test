import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/models/typing_result.dart';
import '../../shared/widgets/ui.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _csv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  Future<void> _exportCsv(BuildContext context) async {
    final rows = <String>[
      'Date,Mode,Net WPM,Raw WPM,Accuracy,CPM,Correct,Incorrect,Extra,Missed,Backspaces,Avg key interval ms,Consistency,Duration',
    ];

    for (final result in appStore.history) {
      rows.add(
        [
          _csv(result.date.toLocal().toString()),
          _csv(result.mode),
          result.wpm.toStringAsFixed(1),
          result.rawWpm.toStringAsFixed(1),
          result.accuracy.toStringAsFixed(1),
          result.cpm.toStringAsFixed(1),
          result.correctCharacters,
          result.incorrectCharacters,
          result.extraCharacters,
          result.missedCharacters,
          result.backspaces,
          result.reactionTimeMs,
          result.consistency.toStringAsFixed(1),
          result.durationSeconds,
        ].join(','),
      );
    }

    final path = await FilePicker.platform.saveFile(
      fileName: 'drews_typing_history.csv',
      bytes: Uint8List.fromList(utf8.encode(rows.join('\n'))),
    );

    if (!context.mounted) return;

    if (path != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('CSV export saved.'.tr())));
    }
  }

  Future<void> _clear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Clear all history?'.tr()),
        content: Text(
          'This permanently removes every saved typing session from this device.'
              .tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Clear history'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await appStore.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        final items = appStore.history;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 28, 30, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                'Test history',
                'Every session saved on this device, ready to review or export.',
                trailing: PopupMenuButton<String>(
                  tooltip: 'Export history as CSV'.tr(),
                  onSelected: (value) {
                    if (value == 'csv') _exportCsv(context);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'csv',
                      child: Text('Export as CSV'.tr()),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.file_download_outlined, size: 17),
                        const SizedBox(width: 8),
                        Text('Export'.tr()),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Total sessions',
                      value: '${items.length}',
                      caption: 'Saved locally',
                      icon: Icons.history_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Average speed',
                      value: appStore.averageWpm.toStringAsFixed(0),
                      caption: 'Words per minute',
                      icon: Icons.speed_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Total words',
                      value: '${appStore.totalWords}',
                      caption: 'Across all sessions',
                      icon: Icons.text_fields_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'All sessions · ${items.length}',
                trailing: items.isEmpty
                    ? null
                    : TextButton(
                        onPressed: () => _clear(context),
                        child: Text(
                          'Clear all'.tr(),
                          style: const TextStyle(color: AppTheme.danger),
                        ),
                      ),
                child: items.isEmpty
                    ? const EmptyState(
                        'No saved sessions',
                        'Complete a typing test and it will be recorded here.',
                        icon: Icons.history_rounded,
                      )
                    : Column(
                        children: items.map((result) {
                          return _HistoryRow(
                            result: result,
                            onDelete: () {
                              appStore.deleteResult(result.id);
                            },
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final TypingResult result;
  final VoidCallback onDelete;

  const _HistoryRow({required this.result, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Give each history entry a clearly defined surface in light mode.
    // Keep the existing subdued surface in dark mode.
    final rowColor = isDark
        ? AppTheme.background.withOpacity(.62)
        : const Color(0xFFF0F2FA);
    final rowBorder = isDark ? AppTheme.border : const Color(0xFFD9DEEC);
    final primaryText = isDark ? Colors.white : const Color(0xFF20243A);
    final secondaryText = isDark ? AppTheme.muted : const Color(0xFF626B82);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: rowColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: rowBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(isDark ? .16 : .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.keyboard_rounded,
              color: AppTheme.accent,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.wpm.toStringAsFixed(0)} WPM  ·  '
                  '${result.accuracy.toStringAsFixed(1)}% accuracy',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${result.mode} · '
                  '${result.date.toLocal().toString().substring(0, 16)}',
                  style: TextStyle(color: secondaryText, fontSize: 10),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              '${result.correctCharacters} correct',
              style: TextStyle(
                color: isDark ? AppTheme.success : const Color(0xFF16834A),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${result.durationSeconds}s',
            style: TextStyle(
              color: secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 7),
          IconButton(
            tooltip: 'Delete session'.tr(),
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: secondaryText,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
