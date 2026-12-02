import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../core/services/typing_engine.dart';
import '../../shared/widgets/ui.dart';

class _Lesson {
  final String title;
  final String desc;
  final String level;
  final String passage;
  final IconData icon;

  const _Lesson(this.title, this.desc, this.level, this.icon, this.passage);
}

const _lessons = <_Lesson>[
  _Lesson(
    'Home row',
    'Build muscle memory on the home keys.',
    'BEGINNER',
    Icons.keyboard_alt_rounded,
    'asdf jkl; asdf jkl; a s d f j k l ; asdf jkl; fjdk sl;a ask fall dad flask;',
  ),
  _Lesson(
    'Finger placement',
    'Practise reaching the correct keys with each finger.',
    'BEGINNER',
    Icons.back_hand_rounded,
    'The quick brown fox jumps over the lazy dog. Keep your wrists relaxed and your fingers curved above the home row.',
  ),
  _Lesson(
    'Top row',
    'Reach the top row without looking down.',
    'BEGINNER',
    Icons.keyboard_arrow_up_rounded,
    'qwerty uiop qwerty uiop quiet power write type your words with a calm and steady rhythm.',
  ),
  _Lesson(
    'Bottom row',
    'Improve control on the lower row.',
    'BEGINNER',
    Icons.keyboard_arrow_down_rounded,
    'zxcv bnm zxcv bnm move your fingers smoothly and return to the home row after each reach.',
  ),
  _Lesson(
    'Accuracy lab',
    'Slow down and make every character count.',
    'INTERMEDIATE',
    Icons.gps_fixed_rounded,
    'Accuracy comes from deliberate movement. Relax your hands, read ahead, and press each key with intention.',
  ),
  _Lesson(
    'Speed bursts',
    'Find a faster rhythm in short intervals.',
    'INTERMEDIATE',
    Icons.bolt_rounded,
    'steady rhythm builds speed faster than tension. stay loose, keep your eyes ahead, and let each word flow.',
  ),
  _Lesson(
    'Difficult words',
    'Train the words that interrupt your flow.',
    'INTERMEDIATE',
    Icons.spellcheck_rounded,
    'rhythm separate necessary awkward business beautiful responsibility accommodate conscientious perseverance',
  ),
  _Lesson(
    'Capitalization',
    'Practise shift-key coordination and proper names.',
    'INTERMEDIATE',
    Icons.text_fields_rounded,
    'The Bright Morning Arrived Quietly, Bringing Fresh Energy And New Possibilities To Everyone.',
  ),
  _Lesson(
    'Numbers & symbols',
    'Get comfortable with numbers and punctuation.',
    'ADVANCED',
    Icons.numbers_rounded,
    r'2026 = (48 * 12) / 3; price: $19.95, tax: 8.5%, total: $21.65. Version 2.4.1 is ready!',
  ),
  _Lesson(
    'Punctuation flow',
    'Move naturally through commas, quotes and pauses.',
    'ADVANCED',
    Icons.format_quote_rounded,
    '“Precision is not an act,” she said, “but a habit.” Keep the pace smooth; let punctuation guide your rhythm.',
  ),
  _Lesson(
    'Paragraph endurance',
    'Maintain accuracy over a longer passage.',
    'ADVANCED',
    Icons.article_rounded,
    'Learning to type well is a gradual process. At first, every movement requires attention, but practice builds familiarity. Over time, your fingers begin to find the keys naturally, your eyes move ahead of your hands, and your rhythm becomes more consistent. The goal is not simply to type faster; it is to communicate clearly, comfortably, and accurately.',
  ),
  _Lesson(
    'Programming syntax',
    'Practise the punctuation used in code.',
    'EXPERT',
    Icons.code_rounded,
    r'final total = items.map((item) => item.price).reduce((a, b) => a + b); if (total >= 100) { print("Discount applied: 10%"); } // done',
  ),
];

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 28, 30, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                'Practice & lessons',
                'Focused exercises for accuracy, speed, control and confidence.',
              ),
              SectionCard(
                title: 'Your learning path',
                subtitle:
                    'Progress from fundamentals to advanced typing control',
                child: Row(
                  children: [
                    _pathStep('01', 'FOUNDATION', 'Home row & reach', true),
                    _pathConnector(),
                    _pathStep(
                      '02',
                      'CONTROL',
                      'Accuracy & rhythm',
                      appStore.history.isNotEmpty,
                    ),
                    _pathConnector(),
                    _pathStep(
                      '03',
                      'FLUENCY',
                      'Speed & endurance',
                      appStore.bestWpm >= 40,
                    ),
                    _pathConnector(),
                    _pathStep(
                      '04',
                      'MASTERY',
                      'Code & symbols',
                      appStore.bestWpm >= 60,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('ALL EXERCISES'.tr(),
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.muted,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 1050
                      ? 3
                      : constraints.maxWidth > 700
                      ? 2
                      : 1;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: columns == 1 ? 4.2 : 2.05,
                    ),
                    itemCount: _lessons.length,
                    itemBuilder: (context, index) {
                      return _LessonCard(lesson: _lessons[index]);
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _pathStep(String number, String title, String description, bool active) {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: active
                ? AppTheme.accent.withOpacity(.16)
                : AppTheme.surfaceHover,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppTheme.accent.withOpacity(.5) : AppTheme.border,
            ),
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: active ? AppTheme.accentBright : AppTheme.muted,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          title,
          style: TextStyle(
            fontSize: 9,
            letterSpacing: .8,
            fontWeight: FontWeight.w900,
            color: active ? AppTheme.accentBright : AppTheme.muted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          description,
          style: const TextStyle(fontSize: 10, color: AppTheme.muted),
        ),
      ],
    ),
  );
}

Widget _pathConnector() {
  return Container(
    width: 18,
    height: 1,
    margin: const EdgeInsets.only(bottom: 32),
    color: AppTheme.border,
  );
}

class _LessonCard extends StatelessWidget {
  final _Lesson lesson;

  const _LessonCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(lesson.icon, color: AppTheme.accent, size: 20),
                ),
                const Spacer(),
                Pill(
                  lesson.level,
                  color: lesson.level == 'BEGINNER'
                      ? AppTheme.cyan
                      : lesson.level == 'EXPERT'
                      ? AppTheme.warning
                      : AppTheme.accent,
                ),
              ],
            ),
            const Spacer(),
            Text(
              lesson.title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              lesson.desc,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${lesson.passage.length} characters',
                  style: const TextStyle(color: AppTheme.muted, fontSize: 10),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _PracticeSession(lesson: lesson),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: Text('Start lesson'.tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PracticeSession extends StatefulWidget {
  final _Lesson lesson;

  const _PracticeSession({required this.lesson});

  @override
  State<_PracticeSession> createState() => _PracticeSessionState();
}

class _PracticeSessionState extends State<_PracticeSession> {
  late TypingEngine engine;

  final controller = TextEditingController();
  final focus = FocusNode();

  Timer? timer;

  int remaining = 60;

  bool started = false;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    engine = TypingEngine(widget.lesson.passage);
  }

  void _changed(String value) {
    if (finished) return;

    engine.replaceInput(value);

    if (!started && value.isNotEmpty) {
      started = true;
      engine.start();

      timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || finished) {
          timer.cancel();
          return;
        }

        if (remaining <= 1) {
          setState(() {
            remaining = 0;
          });
          _finish();
        } else {
          setState(() {
            remaining--;
          });
        }
      });
    }

    setState(() {});

    if (engine.isComplete) {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (finished) return;

    finished = true;
    timer?.cancel();

    final elapsed = 60 - remaining;
    final result = engine.result(
      durationSeconds: elapsed < 1 ? 1 : elapsed,
      mode: 'Practice · ${widget.lesson.title}',
    );

    await appStore.addResult(result);

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Lesson complete'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${result.wpm.toStringAsFixed(0)} WPM',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '${result.accuracy.toStringAsFixed(1)}% accuracy · '
                '${result.correctCharacters} correct characters',
              ),
              const SizedBox(height: 10),
              Text('Your session has been added to history and challenge progress.'.tr(),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Done'.tr()),
            ),
          ],
        );
      },
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _restart() {
    timer?.cancel();

    setState(() {
      remaining = 60;
      started = false;
      finished = false;
      controller.clear();
      engine = TypingEngine(widget.lesson.passage);
    });

    focus.requestFocus();
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.lesson.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${widget.lesson.level} LESSON',
                              style: const TextStyle(
                                color: AppTheme.muted,
                                fontSize: 9,
                                letterSpacing: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Pill('60 SECOND DRILL'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Time left',
                          value: '00:${remaining.toString().padLeft(2, '0')}',
                          caption: started
                              ? 'Session in progress'
                              : 'Starts on first key',
                          icon: Icons.timer_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Live WPM',
                          value: engine.wpm.toStringAsFixed(0),
                          caption: 'Net typing speed',
                          icon: Icons.speed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Accuracy',
                          value: '${engine.accuracy.toStringAsFixed(1)}%',
                          caption: 'Character accuracy',
                          icon: Icons.gps_fixed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SectionCard(
                    title: 'Type the passage',
                    subtitle:
                        'The lesson begins when you enter your first character.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.lesson.passage,
                          style: const TextStyle(
                            fontSize: 17,
                            height: 1.9,
                            letterSpacing: .2,
                            color: AppTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: controller,
                          focusNode: focus,
                          readOnly: finished,
                          autofocus: true,
                          maxLines: 4,
                          minLines: 3,
                          onChanged: _changed,
                          style: const TextStyle(fontSize: 16, height: 1.7),
                          decoration: InputDecoration(
                            hintText: 'Start typing the passage here…'.tr(),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            FilledButton.icon(
                              onPressed: finished ? null : _finish,
                              icon: const Icon(Icons.flag_rounded, size: 17),
                              label: Text('Finish lesson'.tr()),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: _restart,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: Text('Restart'.tr()),
                            ),
                          ],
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
  }
}
