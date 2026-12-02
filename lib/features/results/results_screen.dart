import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/models/typing_result.dart';
import '../../shared/widgets/ui.dart';

class ResultsScreen extends StatelessWidget {
  final TypingResult result;
  final VoidCallback onRetry;
  const ResultsScreen({super.key, required this.result, required this.onRetry});

  String get _summary => [
    'Drews Typing Speed Tester',
    '${result.wpm.toStringAsFixed(0)} WPM · ${result.accuracy.toStringAsFixed(1)}% accuracy',
    'Raw WPM: ${result.rawWpm.toStringAsFixed(0)} · CPM: ${result.cpm.toStringAsFixed(0)}',
    'Correct: ${result.correctCharacters} · Incorrect: ${result.incorrectCharacters} · Backspaces: ${result.backspaces}',
    'Duration: ${result.durationSeconds}s',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(30, 28, 30, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SESSION COMPLETE'.tr(), style: TextStyle(color: AppTheme.cyan, fontSize: 9, letterSpacing: 1.8, fontWeight: FontWeight.w900)),
                          SizedBox(height: 8),
                          Text('That’s a wrap.'.tr(), style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -1)),
                          SizedBox(height: 5),
                          Text('Here is your performance breakdown. Your result has been saved locally.'.tr(), style: TextStyle(color: AppTheme.muted, fontSize: 12)),
                        ],
                      ),
                    ),
                    Pill(result.mode.toUpperCase(), color: AppTheme.accent),
                  ]),
                  const SizedBox(height: 24),
                  LayoutBuilder(builder: (context, constraints) {
                    final columns = constraints.maxWidth > 800 ? 4 : 2;
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: 1.7,
                      children: [
                        StatCard(label: 'Net WPM', value: result.wpm.toStringAsFixed(0), caption: 'Adjusted typing speed', icon: Icons.speed_rounded),
                        StatCard(label: 'Accuracy', value: '${result.accuracy.toStringAsFixed(1)}%', caption: 'Correct characters', icon: Icons.gps_fixed_rounded, tint: AppTheme.cyan),
                        StatCard(label: 'Raw WPM', value: result.rawWpm.toStringAsFixed(0), caption: 'Before error adjustment', icon: Icons.bolt_rounded, tint: AppTheme.warning),
                        StatCard(label: 'CPM', value: result.cpm.toStringAsFixed(0), caption: 'Characters per minute', icon: Icons.text_fields_rounded, tint: AppTheme.success),
                      ],
                    );
                  }),
                  const SizedBox(height: 16),
                  LayoutBuilder(builder: (context, constraints) {
                    final accuracyCard = SectionCard(
                      title: 'Accuracy & consistency',
                      child: Row(children: [
                        SizedBox(width: 110, height: 110, child: CustomPaint(painter: _RingPainter(result.accuracy))),
                        const SizedBox(width: 18),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${result.accuracy.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
                          Text('Character accuracy'.tr(), style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                          const SizedBox(height: 10),
                          ProgressLine(value: result.consistency / 100),
                          const SizedBox(height: 7),
                          Text('Consistency score · ${result.consistency.toStringAsFixed(1)}%', style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
                        ])),
                      ]),
                    );
                    final breakdownCard = SectionCard(
                      title: 'Character breakdown',
                      child: Column(children: [
                        _bar('Correct', result.correctCharacters, result.totalCharacters, AppTheme.success),
                        const SizedBox(height: 13),
                        _bar('Incorrect', result.incorrectCharacters, result.totalCharacters, AppTheme.danger),
                        const SizedBox(height: 13),
                        _bar('Extra', result.extraCharacters, result.totalCharacters, AppTheme.warning),
                        const SizedBox(height: 13),
                        _bar('Missed', result.missedCharacters, result.totalCharacters, AppTheme.muted),
                      ]),
                    );
                    if (constraints.maxWidth > 780) {
                      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: accuracyCard),
                        const SizedBox(width: 14),
                        Expanded(child: breakdownCard),
                      ]);
                    }
                    return Column(children: [accuracyCard, const SizedBox(height: 14), breakdownCard]);
                  }),
                  const SizedBox(height: 16),
                  SectionCard(
                    title: 'Detailed metrics',
                    child: Wrap(spacing: 0, runSpacing: 18, children: [
                      _metric('Correct characters', '${result.correctCharacters}', AppTheme.success),
                      _metric('Incorrect characters', '${result.incorrectCharacters}', AppTheme.danger),
                      _metric('Extra characters', '${result.extraCharacters}', AppTheme.warning),
                      _metric('Missed characters', '${result.missedCharacters}', AppTheme.muted),
                      _metric('Backspaces', '${result.backspaces}', AppTheme.accent),
                      _metric('Error rate', '${(100 - result.accuracy).clamp(0, 100).toStringAsFixed(1)}%', AppTheme.danger),
                      _metric('Duration', '${result.durationSeconds}s', AppTheme.muted),
                      _metric('Avg. key interval', '${result.reactionTimeMs} ms', AppTheme.accent),
                      _metric('Words typed', '${result.wordsTyped}', AppTheme.cyan),
                    ]),
                  ),
                  const SizedBox(height: 22),
                  Row(children: [
                    FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: Text('Try again'.tr())),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: _summary));
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Result summary copied'.tr())));
                      },
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: Text('Copy result'.tr()),
                    ),
                    const Spacer(),
                    TextButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded, size: 17), label: Text('Back to app'.tr())),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _metric(String label, String value, Color color) => SizedBox(
  width: 155,
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: color)),
    const SizedBox(height: 3),
    Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
  ]),
);

Widget _bar(String label, int value, int total, Color color) => Row(children: [
  SizedBox(width: 70, child: Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 11))),
  Expanded(child: ProgressLine(value: total == 0 ? 0 : value / total, color: color, height: 7)),
  const SizedBox(width: 10),
  SizedBox(width: 28, child: Text('$value', textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
]);

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round..color = AppTheme.surfaceHover;
    canvas.drawArc(rect.deflate(7), -1.5708, 6.2832, false, paint);
    paint.color = AppTheme.cyan;
    canvas.drawArc(rect.deflate(7), -1.5708, 6.2832 * (value.clamp(0, 100).toDouble() / 100), false, paint);
  }
  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}
