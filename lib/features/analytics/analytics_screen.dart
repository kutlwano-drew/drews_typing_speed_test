import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/models/typing_result.dart';
import '../../shared/widgets/ui.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String period = '30 days';

  List<TypingResult> _filtered() {
    if (period == 'All time') {
      return appStore.history;
    }

    final days = period == '7 days'
        ? 7
        : period == '90 days'
        ? 90
        : period == '365 days'
        ? 365
        : 30;

    return appStore.history.where((result) {
      final age = DateTime.now().difference(result.date).inDays;
      return age >= 0 && age < days;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        final items = _filtered();

        final avg = items.isEmpty
            ? 0.0
            : items.map((item) => item.wpm).reduce((a, b) => a + b) /
                  items.length;

        final accuracy = items.isEmpty
            ? 0.0
            : items.map((item) => item.accuracy).reduce((a, b) => a + b) /
                  items.length;

        final best = items.isEmpty
            ? 0.0
            : items.map((item) => item.wpm).reduce((a, b) => a > b ? a : b);

        final words = items.fold<int>(
          0,
          (sum, result) => sum + result.wordsTyped,
        );

        final trend = items.reversed.take(14).map((result) {
          return result.wpm;
        }).toList();

        final weakKeys = <String, int>{};

        for (final result in items) {
          for (final entry in result.mistakes.entries) {
            weakKeys[entry.key] = (weakKeys[entry.key] ?? 0) + entry.value;
          }
        }

        final weakEntries = weakKeys.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 28, 30, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                'Statistics & analytics',
                'Understand your strengths, track your trends and spot opportunities to improve.',
                trailing: DropdownButton<String>(
                  value: period,
                  items:
                      const [
                        '7 days',
                        '30 days',
                        '90 days',
                        '365 days',
                        'All time',
                      ].map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value.tr()),
                        );
                      }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        period = value;
                      });
                    }
                  },
                ),
              ),

              // Statistics cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = MediaQuery.sizeOf(context).width;

                  final columns = width >= 1100
                      ? 4
                      : width >= 700
                      ? 2
                      : 1;

                  final cardHeight = width < 500 ? 142.0 : 150.0;

                  final cards = [
                    StatCard(
                      label: 'Average speed',
                      value: avg.toStringAsFixed(1),
                      caption: 'WPM in selected period',
                      icon: Icons.speed_rounded,
                    ),
                    StatCard(
                      label: 'Best performance',
                      value: best.toStringAsFixed(0),
                      caption: 'Personal best WPM',
                      icon: Icons.emoji_events_rounded,
                      tint: AppTheme.warning,
                    ),
                    StatCard(
                      label: 'Average accuracy',
                      value: '${accuracy.toStringAsFixed(1)}%',
                      caption: 'Character accuracy',
                      icon: Icons.gps_fixed_rounded,
                      tint: AppTheme.cyan,
                    ),
                    StatCard(
                      label: 'Words typed',
                      value: '$words',
                      caption: 'Across ${items.length} tests',
                      icon: Icons.text_fields_rounded,
                      tint: AppTheme.success,
                    ),
                  ];

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cards.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      mainAxisExtent: cardHeight,
                    ),
                    itemBuilder: (context, index) {
                      return cards[index];
                    },
                  );
                },
              ),

              const SizedBox(height: 15),

              SectionCard(
                title: 'Speed over time',
                subtitle: 'Recent saved sessions · WPM',
                trailing: Pill(period.toUpperCase()),
                child: SizedBox(
                  height: 230,
                  child: trend.length < 2
                      ? const EmptyState(
                          'Not enough data yet',
                          'Complete at least two tests in this period to see a trend.',
                        )
                      : _AnalyticsChart(values: trend),
                ),
              ),

              const SizedBox(height: 15),

              SectionCard(
                title: 'Keyboard error heatmap',
                subtitle:
                    'Keys with more recorded errors are highlighted more strongly',
                child: _KeyHeatmap(
                  mistakes: weakKeys,
                  layout: appStore.keyboardLayout,
                ),
              ),

              const SizedBox(height: 15),

              LayoutBuilder(
                builder: (context, constraints) {
                  final left = SectionCard(
                    title: 'Performance breakdown',
                    child: Column(
                      children: [
                        _breakdown(
                          'Correct characters',
                          items.fold(
                            0,
                            (value, result) => value + result.correctCharacters,
                          ),
                          AppTheme.success,
                        ),
                        const SizedBox(height: 14),
                        _breakdown(
                          'Incorrect characters',
                          items.fold(
                            0,
                            (value, result) =>
                                value + result.incorrectCharacters,
                          ),
                          AppTheme.danger,
                        ),
                        const SizedBox(height: 14),
                        _breakdown(
                          'Backspaces',
                          items.fold(
                            0,
                            (value, result) => value + result.backspaces,
                          ),
                          AppTheme.accent,
                        ),
                        const SizedBox(height: 14),
                        _breakdown(
                          'Practice time',
                          items.fold(
                                0,
                                (value, result) =>
                                    value + result.durationSeconds,
                              ) ~/
                              60,
                          AppTheme.cyan,
                          suffix: ' min',
                        ),
                      ],
                    ),
                  );

                  final right = SectionCard(
                    title: 'What your data says',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _insight(
                          Icons.trending_up_rounded,
                          'Speed baseline',
                          items.isEmpty
                              ? 'Complete your first test to establish a baseline.'
                              : 'Your average in this period is '
                                    '${avg.toStringAsFixed(1)} WPM, with a best of '
                                    '${best.toStringAsFixed(0)} WPM.',
                        ),
                        const SizedBox(height: 14),
                        _insight(
                          Icons.gps_fixed_rounded,
                          'Accuracy focus',
                          items.isEmpty
                              ? 'Accuracy insights appear after your first session.'
                              : accuracy >= 97
                              ? 'Your accuracy is strong. Protect it as you work on speed.'
                              : 'Slow down slightly and aim for clean, deliberate keystrokes.',
                        ),
                        const SizedBox(height: 14),
                        _insight(
                          Icons.local_fire_department_rounded,
                          'Consistency',
                          items.isEmpty
                              ? 'Build a small daily habit to start your streak.'
                              : 'Your current streak is ${appStore.currentStreak} days; '
                                    'your longest is ${appStore.longestStreak} days.',
                        ),
                        const SizedBox(height: 14),
                        _insight(
                          Icons.keyboard_rounded,
                          'Keys to practise',
                          weakEntries.isEmpty
                              ? 'No repeated key errors recorded yet.'
                              : 'Your most-missed key in this period is '
                                    '“${weakEntries.first.key}” '
                                    '(${weakEntries.first.value} errors).',
                        ),
                      ],
                    ),
                  );

                  if (constraints.maxWidth > 850) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: left),
                        const SizedBox(width: 14),
                        Expanded(child: right),
                      ],
                    );
                  }

                  return Column(
                    children: [left, const SizedBox(height: 14), right],
                  );
                },
              ),

              const SizedBox(height: 15),

              SectionCard(
                title: 'Personal records',
                child: Wrap(
                  spacing: 32,
                  runSpacing: 18,
                  children: [
                    _record('Highest WPM', appStore.bestWpm.toStringAsFixed(0)),
                    _record(
                      'Best accuracy',
                      '${appStore.bestAccuracy.toStringAsFixed(1)}%',
                    ),
                    _record('Longest streak', '${appStore.longestStreak} days'),
                    _record('Lifetime words', '${appStore.totalWords}'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _breakdown(String label, int value, Color color, {String suffix = ''}) {
  return Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: AppTheme.muted, fontSize: 11),
        ),
      ),
      Text(
        '$value$suffix',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    ],
  );
}

Widget _insight(IconData icon, String title, String text) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppTheme.accent.withOpacity(.12),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 16, color: AppTheme.accent),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
            ),
            const SizedBox(height: 3),
            Text(
              text,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 10,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _record(String title, String value) {
  return SizedBox(
    width: 145,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        Text(
          title,
          style: const TextStyle(color: AppTheme.muted, fontSize: 10),
        ),
      ],
    ),
  );
}

class _AnalyticsChart extends StatelessWidget {
  final List<double> values;

  const _AnalyticsChart({required this.values});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AnalyticsPainter(values),
      child: const SizedBox.expand(),
    );
  }
}

class _AnalyticsPainter extends CustomPainter {
  final List<double> values;

  _AnalyticsPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final maximum = values.reduce((a, b) => a > b ? a : b) + 5;

    final minimum = (values.reduce((a, b) => a < b ? a : b) - 5)
        .clamp(0, double.infinity)
        .toDouble();

    final range = (maximum - minimum).abs() < 1 ? 1.0 : maximum - minimum;

    final grid = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 1;

    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final points = List.generate(
      values.length,
      (index) => Offset(
        size.width * index / (values.length - 1),
        size.height - (values[index] - minimum) / range * size.height,
      ),
    );

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (var i = 1; i < points.length; i++) {
      final middle = (points[i].dx + points[i - 1].dx) / 2;

      path.cubicTo(
        middle,
        points[i - 1].dy,
        middle,
        points[i].dy,
        points[i].dx,
        points[i].dy,
      );
    }

    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [AppTheme.cyan.withOpacity(.2), AppTheme.cyan.withOpacity(0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.cyan
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = AppTheme.cyan);
    }
  }

  @override
  bool shouldRepaint(covariant _AnalyticsPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}

class _KeyHeatmap extends StatelessWidget {
  final Map<String, int> mistakes;
  final String layout;

  const _KeyHeatmap({required this.mistakes, required this.layout});

  @override
  Widget build(BuildContext context) {
    final maxErrors = mistakes.values.isEmpty
        ? 1
        : mistakes.values.reduce((a, b) => a > b ? a : b);

    final rows = layout == 'AZERTY'
        ? ['azertyuiop', 'qsdfghjklm', 'wxcvbn']
        : layout == 'Dvorak'
        ? ['pyfgcrl', 'aoeuidhtns', 'qjkxbmwvz']
        : layout == 'Colemak'
        ? ['qwfpgjluy', 'arstdhneio', 'zxcvbkm']
        : ['qwertyuiop', 'asdfghjkl', 'zxcvbnm'];

    return Column(
      children: [
        for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
          Padding(
            padding: EdgeInsets.only(
              bottom: 8,
              left: (rowIndex * 20).toDouble(),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: rows[rowIndex].split('').map((key) {
                final count = mistakes[key] ?? 0;
                final intensity = count / maxErrors;

                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 39,
                    decoration: BoxDecoration(
                      color: count == 0
                          ? Theme.of(context).dividerColor.withOpacity(.22)
                          : AppTheme.danger.withOpacity(.12 + intensity * .55),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: count == 0
                            ? Theme.of(context).dividerColor
                            : AppTheme.danger.withOpacity(
                                .25 + intensity * .55,
                              ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          key.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: count == 0
                                ? AppTheme.muted
                                : AppTheme.danger,
                          ),
                        ),
                        if (count > 0)
                          Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 8,
                              color: AppTheme.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, size: 7, color: AppTheme.surfaceHover),
            const SizedBox(width: 5),
            Text(
              'No errors recorded'.tr(),
              style: const TextStyle(color: AppTheme.muted, fontSize: 9),
            ),
            const SizedBox(width: 18),
            Icon(Icons.circle, size: 7, color: AppTheme.danger),
            const SizedBox(width: 5),
            Text(
              'More errors'.tr(),
              style: const TextStyle(color: AppTheme.muted, fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }
}
