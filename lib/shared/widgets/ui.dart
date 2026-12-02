import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../app/theme/app_theme.dart';

class PageHeader extends StatelessWidget {
  final String title, subtitle;
  final Widget? trailing;
  const PageHeader(this.title, this.subtitle, {super.key, this.trailing});
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.tr(), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.8)),
        const SizedBox(height: 7), Text(subtitle.tr(), style: const TextStyle(color: AppTheme.muted, fontSize: 13)),
      ])), if (trailing != null) trailing!,
    ]),
  );
}

class StatCard extends StatelessWidget {
  final String label, value, caption;
  final IconData icon;
  final Color? tint;
  const StatCard({super.key, required this.label, required this.value, required this.caption, required this.icon, this.tint});
  @override Widget build(BuildContext context) {
    final color = tint ?? AppTheme.accent;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(label.tr().toUpperCase(), style: const TextStyle(color: AppTheme.muted, fontSize: 10, letterSpacing: 1.15, fontWeight: FontWeight.w700))),
        Container(width: 34, height: 34, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: color, size: 18)),
      ]), const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 29, fontWeight: FontWeight.w800, letterSpacing: -1)),
      const SizedBox(height: 4), Text(caption.tr(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
    ])));
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final String? subtitle;
  final Widget? trailing;
  const SectionCard({super.key, required this.title, required this.child, this.subtitle, this.trailing});
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(21), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title.tr(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -.15)), if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!.tr(), style: const TextStyle(color: AppTheme.muted, fontSize: 11))]])), if (trailing != null) trailing!]),
    const SizedBox(height: 18), child,
  ])));
}

class EmptyState extends StatelessWidget {
  final String title, detail;
  final IconData icon;
  const EmptyState(this.title, this.detail, {super.key, this.icon = Icons.auto_graph_rounded});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 54, height: 54, decoration: BoxDecoration(color: AppTheme.accent.withOpacity(.10), borderRadius: BorderRadius.circular(17)), child: Icon(icon, size: 25, color: AppTheme.accent)),
    const SizedBox(height: 13), Text(title.tr(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
    const SizedBox(height: 5), Text(detail.tr(), textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.5)),
  ])));
}

class ProgressLine extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const ProgressLine({super.key, required this.value, this.color = AppTheme.accent, this.height = 7});
  @override Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: value.clamp(0,1).toDouble(), minHeight: height, backgroundColor: Theme.of(context).dividerColor.withOpacity(.35), valueColor: AlwaysStoppedAnimation(color)));
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, {super.key, this.color = AppTheme.accent});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(30)), child: Text(text.tr(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .35)));
}
