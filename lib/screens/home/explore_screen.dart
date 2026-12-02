import 'package:flutter/material.dart';
import 'package:unclear/widgets/feed.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Latest posts', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        const Feed(),
      ],
    );
  }
}
