import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/widgets/ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: appStore,
    builder: (context, _) {
      final s = appStore;
      final recent = s.history.take(7).toList();
      return SingleChildScrollView(padding: const EdgeInsets.fromLTRB(30, 28, 30, 36), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader('Your typing journey', 'A clear view of your progress, consistency and personal records.', trailing: FilledButton.icon(onPressed: () => context.go('/typing'), icon: const Icon(Icons.play_arrow_rounded, size: 18), label: Text('Start a test'.tr()))),
        LayoutBuilder(builder: (context, c) {
          final count = c.maxWidth > 1050 ? 4 : c.maxWidth > 650 ? 2 : 1;
          return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: count, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: count == 1 ? 3.1 : 1.65, children: [
            StatCard(label: 'Average WPM', value: s.averageWpm.toStringAsFixed(0), caption: 'Across ${s.history.length} tests', icon: Icons.speed_rounded),
            StatCard(label: 'Average accuracy', value: '${s.averageAccuracy.toStringAsFixed(1)}%', caption: 'Lifetime average', icon: Icons.gps_fixed_rounded, tint: AppTheme.cyan),
            StatCard(label: 'Best WPM', value: s.bestWpm.toStringAsFixed(0), caption: 'Personal record', icon: Icons.emoji_events_rounded, tint: AppTheme.warning),
            StatCard(label: 'Tests completed', value: '${s.history.length}', caption: '${s.totalWords} words typed', icon: Icons.task_alt_rounded, tint: AppTheme.success),
          ]);
        }),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth > 850;
          final chart = SectionCard(title: 'Speed progression', subtitle: 'Your most recent sessions · words per minute', trailing: const Pill('LIFETIME'), child: SizedBox(height: 208, child: s.history.length < 2 ? const EmptyState('Your progress chart is waiting', 'Complete a few typing tests to see your speed trend.') : _ProgressChart(values: s.history.reversed.take(12).map((r) => r.wpm).toList())));
          final goal = SectionCard(title: 'Daily practice goal', subtitle: 'Consistency compounds over time', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${s.minutesToday}', style: const TextStyle(fontSize: 31, fontWeight: FontWeight.w900, letterSpacing: -1)), Padding(padding: EdgeInsets.only(bottom: 5, left: 5), child: Text('min today'.tr(), style: TextStyle(color: AppTheme.muted, fontSize: 11))), const Spacer(), Text('${(s.dailyGoalProgress * 100).round()}%', style: const TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.w800))]),
            const SizedBox(height: 12), ProgressLine(value: s.dailyGoalProgress, color: AppTheme.cyan, height: 9), const SizedBox(height: 10),
            Text('${s.dailyGoal} minute daily target · ${s.wordsToday} words typed today', style: const TextStyle(color: AppTheme.muted, fontSize: 11)), const SizedBox(height: 15),
            Row(children: [const Icon(Icons.local_fire_department_rounded, color: AppTheme.warning, size: 18), const SizedBox(width: 6), Text('${s.currentStreak} day streak', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), const Spacer(), Text('Best: ${s.longestStreak} days', style: const TextStyle(color: AppTheme.muted, fontSize: 10))]),
          ]));
          if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: chart), const SizedBox(width: 16), Expanded(flex: 2, child: goal)]);
          return Column(children: [chart, const SizedBox(height: 14), goal]);
        }),
        const SizedBox(height: 16),
        SectionCard(title: 'Activity this week', subtitle: 'A small session each day builds momentum', child: _ActivityWeek()),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final recentCard = SectionCard(title: 'Recent sessions', trailing: TextButton(onPressed: () => context.go('/history'), child: Text('View history'.tr())), child: s.history.isEmpty ? const EmptyState('No sessions yet', 'Your completed tests will appear here.', icon: Icons.keyboard_alt_outlined) : Column(children: recent.map((r) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Container(width: 36, height: 36, decoration: BoxDecoration(color: AppTheme.accent.withOpacity(.12), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.keyboard_rounded, color: AppTheme.accent, size: 17)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${r.wpm.toStringAsFixed(0)} WPM · ${r.accuracy.toStringAsFixed(1)}% accuracy', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)), Text('${r.mode} test · ${r.date.toLocal().toString().substring(0, 16)}', style: const TextStyle(color: AppTheme.muted, fontSize: 10))])), Text('${r.durationSeconds}s', style: const TextStyle(color: AppTheme.muted, fontSize: 11))]))).toList()));
          final insight = SectionCard(title: 'Your next milestone', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Pill('UP NEXT', color: AppTheme.cyan), const SizedBox(height: 12), Text(s.bestWpm >= 100 ? 'Build consistency above 100 WPM' : s.bestWpm >= 60 ? 'Push toward the 100 WPM club' : 'Build a steady 40 WPM foundation', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.25)), const SizedBox(height: 7), Text(s.history.isEmpty ? 'Take your first test to establish a baseline.' : 'Your current personal best is ${s.bestWpm.toStringAsFixed(0)} WPM. Keep accuracy high as you increase pace.', style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.5)), const SizedBox(height: 15), OutlinedButton.icon(onPressed: () => context.go('/challenges'), icon: const Icon(Icons.emoji_events_outlined, size: 16), label: Text('Explore challenges'.tr()))]));
          if (c.maxWidth > 850) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: recentCard), const SizedBox(width: 16), Expanded(flex: 2, child: insight)]);
          return Column(children: [recentCard, const SizedBox(height: 14), insight]);
        }),
      ]));
    },
  );
}

class _ProgressChart extends StatelessWidget {
  final List<double> values;
  const _ProgressChart({required this.values});
  @override Widget build(BuildContext context) => CustomPaint(painter: _ChartPainter(values), child: const SizedBox.expand());
}
class _ChartPainter extends CustomPainter {
  final List<double> values;
  _ChartPainter(this.values);
  @override void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxV = values.reduce((a,b) => a>b?a:b) + 8;
    final minV = (values.reduce((a,b) => a<b?a:b) - 8).clamp(0, double.infinity).toDouble();
    final range = (maxV-minV).abs() < 1 ? 1.0 : maxV-minV;
    final grid = Paint()..color = AppTheme.border..strokeWidth = 1;
    for (var i=0;i<4;i++) { final y = size.height*i/3; canvas.drawLine(Offset(0,y), Offset(size.width,y), grid); }
    final points = <Offset>[];
    for (var i=0;i<values.length;i++) { points.add(Offset(size.width*i/(values.length-1), size.height-(values[i]-minV)/range*size.height)); }
    final path = Path()..moveTo(points.first.dx,points.first.dy);
    for(var i=1;i<points.length;i++){final mid=(points[i-1].dx+points[i].dx)/2;path.cubicTo(mid,points[i-1].dy,mid,points[i].dy,points[i].dx,points[i].dy);}
    final fill = Path.from(path)..lineTo(size.width,size.height)..lineTo(0,size.height)..close();
    canvas.drawPath(fill, Paint()..shader=LinearGradient(colors:[AppTheme.accent.withOpacity(.24),AppTheme.accent.withOpacity(0)],begin:Alignment.topCenter,end:Alignment.bottomCenter).createShader(Offset.zero&size));
    canvas.drawPath(path, Paint()..color=AppTheme.accent..strokeWidth=2.8..style=PaintingStyle.stroke..strokeCap=StrokeCap.round);
    for(final p in points){canvas.drawCircle(p,3.4,Paint()..color=AppTheme.accentBright);canvas.drawCircle(p,1.6,Paint()..color=AppTheme.background);}
  }
  @override bool shouldRepaint(covariant _ChartPainter old) => old.values != values;
}

class _ActivityWeek extends StatelessWidget {
  @override Widget build(BuildContext context) {
    final now=DateTime.now();
    return Row(children: List.generate(7,(i){final day=DateTime(now.year,now.month,now.day).subtract(Duration(days:6-i));final count=appStore.history.where((r)=>r.date.year==day.year&&r.date.month==day.month&&r.date.day==day.day).length;final active=count>0;return Expanded(child: Column(children:[Container(height:36,margin:const EdgeInsets.symmetric(horizontal:5),decoration:BoxDecoration(color:active?AppTheme.accent.withOpacity((.25+count*.16).clamp(.25,.85).toDouble()):AppTheme.surfaceHover,borderRadius:BorderRadius.circular(9),border:Border.all(color:active?AppTheme.accent.withOpacity(.35):AppTheme.border)),child:Center(child:Text(active?'$count':'·',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:11)))),const SizedBox(height:7),Text(['M','T','W','T','F','S','S'][day.weekday-1],style:const TextStyle(color:AppTheme.muted,fontSize:9))])) ;}));
  }
}
