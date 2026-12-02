import 'package:flutter/material.dart';

/// Wrap a desktop workspace with a Focus widget and supply the app's own
/// shortcut map. This keeps global shortcuts separate from typing input.
class DesktopShortcuts extends StatelessWidget {
  final Widget child;
  final Map<ShortcutActivator, Intent> shortcuts;
  final Map<Type, Action<Intent>> actions;
  const DesktopShortcuts({super.key, required this.child, required this.shortcuts, required this.actions});
  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: shortcuts,
    child: Actions(actions: actions, child: Focus(autofocus: true, child: child)),
  );
}
