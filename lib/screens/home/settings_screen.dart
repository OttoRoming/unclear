import 'package:flutter/material.dart';
import 'package:unclear/widgets/feed.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Text('Settings', style: theme.textTheme.titleLarge)],
    );
  }
}
