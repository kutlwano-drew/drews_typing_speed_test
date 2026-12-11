import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/typing_engine.dart';
import '../../core/services/local_notification_service.dart';
import '../../shared/widgets/ui.dart';
import '../results/results_screen.dart';

class TypingTestScreen extends StatefulWidget {
  const TypingTestScreen({super.key});

  @override
  State<TypingTestScreen> createState() => _TypingTestScreenState();
}

class _TypingTestScreenState extends State<TypingTestScreen> {
  final controller = TextEditingController();
  final inputFocus = FocusNode();
  final inputKey = GlobalKey();

  late TypingEngine engine;

  Timer? ticker;

  String mode = 'Time';
  String content = 'Words';
  String difficulty = 'Medium';

  int seconds = 60;
  int remaining = 60;
  int wordTarget = 50;
  int passageIndex = 0;

  String? customText;

  bool running = false;
  bool paused = false;
  bool finished = false;

  static const _quotes = [
    'Great things are done by a series of small things brought together. Focus on steady progress and keep practising every day.',
    'It always seems impossible until it is done. Small steps, repeated with care, can take you further than a perfect plan.',
    'The secret of getting ahead is getting started. The secret of getting started is breaking your complex tasks into small manageable tasks.',
  ];

  // Raw string: the dollar sign in $best is part of the example code,
  // not Dart interpolation in this application.
  static const _code = r'''
final scores = results.map((item) => item.wpm).toList();

if (scores.isNotEmpty) {
  final best = scores.reduce((a, b) => a > b ? a : b);
  print("Personal best: $best WPM");
}
''';

  static const _wordBank =
      'the quick brown fox jumps over the quiet river while bright morning sunlight moves across the green hills and the city begins another day with focus patience practice rhythm accuracy confidence progress steady hands clear thoughts';

  static const _easyWordBank =
      'the cat sat on the mat and the dog ran in the sun we can read and write each day take a deep breath and keep your hands soft and steady';

  static const _hardWordBank =
      'precision deliberate consistency adaptability synchronization sophisticated architecture analytical perseverance extraordinary methodology complexity optimization efficiency resilience';

  @override
  void initState() {
    super.initState();
    engine = TypingEngine('');
    _reset();
  }

  String _makePassage() {
    String raw;

    if (customText != null) {
      raw = customText!;
    } else if (content == 'Code') {
      raw = _code;
    } else if (mode == 'Quote' || content == 'Quote') {
      raw = _quotes[passageIndex % _quotes.length];
    } else if (content == 'Sentences' || content == 'Paragraphs') {
      final base = samplePassages[passageIndex % samplePassages.length].split(
        RegExp(r'\s+'),
      );

      final count = mode == 'Words'
          ? wordTarget
          : mode == 'Zen'
          ? 120
          : 100;

      final words = List.generate(count, (index) => base[index % base.length]);

      if (content == 'Paragraphs') {
        raw = [
          for (var index = 0; index < words.length; index += 28)
            words.skip(index).take(28).join(' '),
        ].join('\n\n');
      } else {
        raw = words.join(' ');
      }
    } else {
      final source = difficulty == 'Easy'
          ? _easyWordBank
          : difficulty == 'Hard'
          ? _hardWordBank
          : _wordBank;

      final words = source.split(' ');

      final count = mode == 'Words'
          ? wordTarget
          : mode == 'Zen'
          ? 120
          : 100;

      raw = List.generate(count, (index) {
        return words[(index + passageIndex * 3) % words.length];
      }).join(' ');

      if (appStore.punctuationEnabled) {
        raw = raw.replaceAllMapped(
          RegExp(r'\b(day|progress|thoughts)\b'),
          (match) => '${match[0]},',
        );
      }
    }

    if (customText == null && !appStore.punctuationEnabled) {
      raw = raw.replaceAll(RegExp(r"[^A-Za-z0-9\s]"), '');
    }

    if (customText == null && !appStore.numbersEnabled) {
      raw = raw.replaceAll(RegExp(r'[0-9]'), '');
    }

    if (customText != null || content == 'Code' || content == 'Paragraphs') {
      return raw.trim();
    }

    return raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  void _reset() {
    ticker?.cancel();

    controller.clear();

    engine = TypingEngine(_makePassage());

    remaining = seconds;
    running = false;
    paused = false;
    finished = false;

    if (mounted) {
      setState(() {});
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        inputFocus.requestFocus();
      }
    });
  }

  void _start() {
    if (finished || running) return;

    engine.resume();

    setState(() {
      running = true;
      paused = false;
    });

    if (mode == 'Time') {
      ticker?.cancel();

      ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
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
  }

  void _pause() {
    if (!running || finished) return;

    ticker?.cancel();
    engine.pause();

    setState(() {
      running = false;
      paused = true;
    });
  }

  void _onChanged(String value) {
    if (finished || paused) return;

    engine.replaceInput(value);

    if (value.isNotEmpty && appStore.soundEnabled) {
      SystemSound.play(SystemSoundType.click).catchError((_) {});
    }

    if (appStore.smoothScrollEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = inputKey.currentContext;

        if (target != null) {
          Scrollable.ensureVisible(
            target,
            duration: const Duration(milliseconds: 180),
            alignment: .35,
          );
        }
      });
    }

    if (value.isNotEmpty && !running) {
      _start();
    }

    setState(() {});

    if ((mode == 'Words' || mode == 'Quote') && engine.isComplete) {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (finished) return;

    ticker?.cancel();
    if (mode == 'Time' && remaining <= 0) {
      await LocalNotificationService.instance.showTimeUp();
    }

    final elapsed = mode == 'Time'
        ? seconds - remaining
        : engine.elapsedSeconds;

    setState(() {
      finished = true;
      running = false;
      paused = false;
    });

    final result = engine.result(
      durationSeconds: elapsed < 1 ? 1 : elapsed,
      mode: mode,
    );

    await appStore.addResult(result);

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          result: result,
          onRetry: () {
            Navigator.pop(context);
            _reset();
          },
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _editCustomText() async {
    final textController = TextEditingController(text: customText ?? '');

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Create a custom test'.tr()),
          content: SizedBox(
            width: 560,
            child: TextField(
              controller: textController,
              autofocus: true,
              minLines: 8,
              maxLines: 14,
              decoration: InputDecoration(
                hintText: 'Paste or write your own passage…'.tr(),
                alignLabelWithHint: true,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Cancel'.tr()),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, textController.text.trim());
              },
              child: Text('Use passage'.tr()),
            ),
          ],
        );
      },
    );

    textController.dispose();

    if (value != null && value.isNotEmpty) {
      setState(() {
        customText = value;
        content = 'Custom text';
      });

      _reset();
    }
  }

  Future<void> _importText() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
      withData: true,
    );

    if (picked == null || picked.files.isEmpty) return;

    final bytes = picked.files.single.bytes;

    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to read the selected file.'.tr())),
        );
      }
      return;
    }

    final importedText = utf8.decode(bytes, allowMalformed: true).trim();

    if (importedText.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('The selected file is empty.'.tr())),
        );
      }
      return;
    }

    setState(() {
      customText = importedText;
      content = 'Custom text';
    });

    _reset();
  }

  void _changeMode(String value) {
    setState(() {
      mode = value;
      customText = null;

      if (content == 'Custom text') {
        content = 'Words';
      }
    });

    _reset();
  }

  void _changeDuration(int value) {
    setState(() {
      seconds = value;
    });

    _reset();
  }

  void _changeWordTarget(int value) {
    setState(() {
      wordTarget = value;
    });

    _reset();
  }

  @override
  void dispose() {
    ticker?.cancel();
    controller.dispose();
    inputFocus.dispose();
    super.dispose();
  }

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
              PageHeader(
                'Typing test',
                'Find your rhythm. Accuracy first, speed follows.',
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    IconButton(
                      tooltip: 'Restart test'.tr(),
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt_rounded),
                    ),
                    IconButton(
                      tooltip: 'Import text'.tr(),
                      onPressed: _importText,
                      icon: const Icon(Icons.file_upload_outlined),
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Test configuration',
                subtitle: 'Choose a mode and make the session yours',
                child: Wrap(
                  spacing: 18,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _config(
                      'MODE',
                      DropdownButton<String>(
                        value: mode,
                        underline: const SizedBox(),
                        items: const ['Time', 'Words', 'Quote', 'Zen'].map((
                          value,
                        ) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.tr()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _changeMode(value);
                          }
                        },
                      ),
                    ),
                    if (mode == 'Time')
                      _config(
                        'DURATION',
                        DropdownButton<int>(
                          value: seconds,
                          underline: const SizedBox(),
                          items: const [15, 30, 60, 120, 300].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text(
                                value == 300 ? '5 minutes' : '$value seconds',
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              _changeDuration(value);
                            }
                          },
                        ),
                      ),
                    if (mode == 'Words')
                      _config(
                        'WORD COUNT',
                        DropdownButton<int>(
                          value: wordTarget,
                          underline: const SizedBox(),
                          items: const [10, 25, 50, 100, 250, 500].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text('$value words'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              _changeWordTarget(value);
                            }
                          },
                        ),
                      ),
                    _config(
                      'DIFFICULTY',
                      DropdownButton<String>(
                        value: difficulty,
                        underline: const SizedBox(),
                        items: const ['Easy', 'Medium', 'Hard'].map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.tr()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          setState(() {
                            difficulty = value;
                          });

                          _reset();
                        },
                      ),
                    ),
                    _config(
                      'CONTENT',
                      DropdownButton<String>(
                        value: content,
                        underline: const SizedBox(),
                        items:
                            const [
                              'Words',
                              'Sentences',
                              'Paragraphs',
                              'Code',
                              'Quote',
                              'Custom text',
                            ].map((value) {
                              return DropdownMenuItem(
                                value: value,
                                enabled: value != 'Custom text',
                                child: Text(
                                  value == 'Custom text'
                                      ? 'Custom text · import a file'
                                      : value,
                                ),
                              );
                            }).toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          setState(() {
                            content = value;
                            customText = null;
                          });

                          _reset();
                        },
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _importText,
                      icon: const Icon(Icons.upload_file_rounded, size: 16),
                      label: Text('Import .txt'.tr()),
                    ),
                    OutlinedButton.icon(
                      onPressed: _editCustomText,
                      icon: const Icon(Icons.edit_note_rounded, size: 16),
                      label: Text('Custom text'.tr()),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          passageIndex++;
                          customText = null;

                          if (content == 'Custom text') {
                            content = 'Words';
                          }
                        });

                        _reset();
                      },
                      icon: const Icon(Icons.shuffle_rounded, size: 16),
                      label: Text('New passage'.tr()),
                    ),
                  ],
                ),
              ),
              if (appStore.liveStatsEnabled) ...[
                const SizedBox(height: 15),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 900 ? 3 : 1;

                    final wordsRemaining =
                        (wordTarget -
                                (engine.input.trim().isEmpty
                                    ? 0
                                    : engine.input
                                          .trim()
                                          .split(RegExp(r'\s+'))
                                          .length))
                            .clamp(0, wordTarget);

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: columns == 1 ? 4.1 : 2.7,
                      children: [
                        StatCard(
                          label: mode == 'Time'
                              ? 'Time remaining'
                              : mode == 'Words'
                              ? 'Words remaining'
                              : 'Session',
                          value: mode == 'Time'
                              ? '${(remaining ~/ 60).toString().padLeft(2, '0')}:'
                                    '${(remaining % 60).toString().padLeft(2, '0')}'
                              : mode == 'Words'
                              ? '$wordsRemaining'
                              : finished
                              ? 'Done'
                              : running
                              ? 'Live'
                              : 'Ready',
                          caption: paused
                              ? 'Paused'
                              : running
                              ? 'Session in progress'
                              : 'Ready when you are',
                          icon: Icons.timer_outlined,
                          tint: AppTheme.cyan,
                        ),
                        StatCard(
                          label: 'Live WPM',
                          value: engine.wpm.toStringAsFixed(0),
                          caption: 'Net typing speed',
                          icon: Icons.speed_rounded,
                        ),
                        StatCard(
                          label: 'Accuracy',
                          value: '${engine.accuracy.toStringAsFixed(1)}%',
                          caption: 'Correct characters',
                          icon: Icons.gps_fixed_rounded,
                          tint: AppTheme.success,
                        ),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: 15),
              SectionCard(
                title: 'Your passage',
                subtitle: paused
                    ? 'Paused · resume when you are ready'
                    : running
                    ? 'Keep your eyes ahead and let the rhythm settle'
                    : 'Click the input area and begin typing',
                trailing: const Pill('FOCUS MODE'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppTheme.background
                            : const Color(0xFFF0F2F8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      child: SelectableText.rich(
                        TextSpan(
                          children: List.generate(engine.passage.length, (
                            index,
                          ) {
                            final typed = index < engine.input.length;

                            final correct =
                                typed &&
                                engine.input[index] == engine.passage[index];

                            final isCaret = index == engine.input.length;

                            return TextSpan(
                              text: engine.passage[index],
                              style: GoogleFonts.getFont(
                                appStore.typingFont,
                                textStyle: TextStyle(
                                  fontSize: appStore.fontSize,
                                  height: 1.8,
                                  color: typed
                                      ? correct
                                            ? AppTheme.cyan
                                            : AppTheme.danger
                                      : const Color(0xFF6F798D),
                                  backgroundColor: isCaret
                                      ? appStore.caretAnimationEnabled
                                            ? AppTheme.accent.withOpacity(.30)
                                            : AppTheme.accent.withOpacity(.12)
                                      : null,
                                  fontWeight: isCaret
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: inputKey,
                      controller: controller,
                      focusNode: inputFocus,
                      readOnly: paused || finished,
                      onChanged: _onChanged,
                      minLines: 2,
                      maxLines: 4,
                      style: GoogleFonts.getFont(
                        appStore.typingFont,
                        textStyle: TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      decoration: InputDecoration(
                        hintText: paused
                            ? 'Resume to continue…'
                            : 'Start typing here…',
                        prefixIcon: const Icon(Icons.keyboard_alt_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Clear input'.tr(),
                          onPressed: _reset,
                          icon: const Icon(Icons.close_rounded),
                        ),
                        filled: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: running
                              ? null
                              : paused
                              ? _start
                              : () => inputFocus.requestFocus(),
                          icon: Icon(
                            paused
                                ? Icons.play_arrow_rounded
                                : Icons.keyboard_rounded,
                          ),
                          label: Text(
                            paused
                                ? 'Resume'
                                : running
                                ? 'Typing…'
                                : 'Focus input',
                          ),
                        ),
                        const SizedBox(width: 9),
                        if (running)
                          OutlinedButton.icon(
                            onPressed: _pause,
                            icon: const Icon(Icons.pause_rounded, size: 17),
                            label: Text('Pause'.tr()),
                          ),
                        OutlinedButton.icon(
                          onPressed: _reset,
                          icon: const Icon(Icons.restart_alt_rounded, size: 17),
                          label: Text('Restart'.tr()),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: finished ? null : _finish,
                          icon: const Icon(Icons.flag_outlined, size: 16),
                          label: Text('End test'.tr()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.muted,
                    size: 15,
                  ),
                  SizedBox(width: 7),
                  Expanded(
                    child: Text('Tip: your results are saved locally and automatically count toward challenges, streaks and analytics.'.tr(),
                      style: TextStyle(color: AppTheme.muted, fontSize: 10),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _config(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.muted,
            fontSize: 9,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        child,
      ],
    );
  }
}
