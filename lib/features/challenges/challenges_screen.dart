import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/widgets/ui.dart';

class _Challenge {
  final String title, description, reward;
  final IconData icon;
  final double progress;
  const _Challenge(this.title,this.description,this.reward,this.icon,this.progress);
  bool get complete => progress >= 1;
}

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});
  List<_Challenge> _challenges() {
    final s=appStore;
    final results=s.history;
    final count=results.length;
    final highAccuracy=results.where((r)=>r.accuracy>=98).length;
    final longTests=results.where((r)=>r.durationSeconds>=300).length;
    final cleanRun=results.where((r)=>r.accuracy>=95).length;
    return [
      _Challenge('First keystrokes','Complete your first typing test','FIRST TEST',Icons.flag_rounded,(count/1).clamp(0,1).toDouble()),
      _Challenge('Speed builder','Reach 40 WPM in a test','40 WPM',Icons.speed_rounded,(s.bestWpm/40).clamp(0,1).toDouble()),
      _Challenge('Fast fingers','Reach 60 WPM in a test','60 WPM',Icons.bolt_rounded,(s.bestWpm/60).clamp(0,1).toDouble()),
      _Challenge('Century club','Break the 100 WPM barrier','100 WPM',Icons.emoji_events_rounded,(s.bestWpm/100).clamp(0,1).toDouble()),
      _Challenge('Accuracy master','Complete a test with 98% accuracy','98% ACCURACY',(Icons.gps_fixed_rounded),(highAccuracy/1).clamp(0,1).toDouble()),
      _Challenge('Marathon typist','Complete a five-minute test','5 MINUTES',Icons.timer_rounded,(longTests/1).clamp(0,1).toDouble()),
      _Challenge('Consistency is key','Complete ten tests at 95% accuracy or higher','10 CLEAN TESTS',(Icons.verified_rounded),(cleanRun/10).clamp(0,1).toDouble()),
      _Challenge('A thousand words','Type 1,000 words across all sessions','1,000 WORDS',(Icons.menu_book_rounded),(s.totalWords/1000).clamp(0,1).toDouble()),
      _Challenge('Seven-day streak','Practise seven days in a row','7 DAY STREAK',Icons.local_fire_department_rounded,(s.longestStreak/7).clamp(0,1).toDouble()),
    ];
  }
  @override Widget build(BuildContext context) => AnimatedBuilder(animation:appStore,builder:(context,_) {
    final challenges=_challenges(); final completed=challenges.where((c)=>c.complete).length;
    return SingleChildScrollView(padding:const EdgeInsets.fromLTRB(30,28,30,36),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const PageHeader('Challenges & achievements','Earn milestones through real sessions. Every bar below is calculated from your saved results.'),
      SectionCard(title:'Your achievement progress',subtitle:'A snapshot of your milestones so far',child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(crossAxisAlignment:CrossAxisAlignment.end,children:[Text('$completed',style:const TextStyle(fontSize:34,fontWeight:FontWeight.w900,letterSpacing:-1)),Padding(padding:EdgeInsets.only(left:7,bottom:6),child:Text('of 9 unlocked'.tr(),style:TextStyle(color:AppTheme.muted,fontSize:12))),const Spacer(),Pill('${(completed/9*100).round()}% COMPLETE',color:AppTheme.cyan)]),
        const SizedBox(height:12),ProgressLine(value:completed/9,color:AppTheme.cyan,height:9),
      ])),
      const SizedBox(height:18),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 1050
              ? 3
              : constraints.maxWidth > 680
                  ? 2
                  : 1;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              mainAxisExtent: columns == 1 ? 190 : 224,
            ),
            itemCount: challenges.length,
            itemBuilder: (context, i) =>
                _ChallengeCard(challenge: challenges[i]),
          );
        },
      ),
      const SizedBox(height:16),
      SectionCard(title:'Keep your momentum',child:Row(children:[const Icon(Icons.auto_awesome_rounded,color:AppTheme.accent,size:24),const SizedBox(width:13),Expanded(child:Text('Challenges update automatically whenever a test is saved. Try a focused practice lesson if you want to work toward a specific milestone.'.tr(),style:TextStyle(color:AppTheme.muted,fontSize:12,height:1.5))),TextButton(onPressed:()=>context.go('/practice'),child:Text('Practice'.tr()))])),
    ]));
  });
}

class _ChallengeCard extends StatelessWidget {
  final _Challenge challenge;
  const _ChallengeCard({required this.challenge});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (challenge.complete
                              ? AppTheme.success
                              : AppTheme.accent)
                          .withOpacity(.13),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      challenge.icon,
                      color: challenge.complete
                          ? AppTheme.success
                          : AppTheme.accent,
                      size: 19,
                    ),
                  ),
                  const Spacer(),
                  if (challenge.complete)
                    const Pill('UNLOCKED', color: AppTheme.success)
                  else
                    Pill('${(challenge.progress * 100).round()}%'),
                ],
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          challenge.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          challenge.description,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: ProgressLine(
                      value: challenge.progress,
                      color: challenge.complete
                          ? AppTheme.success
                          : AppTheme.accent,
                      height: 5,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      challenge.reward,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .6,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
