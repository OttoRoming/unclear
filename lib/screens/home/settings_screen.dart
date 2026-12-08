import 'package:flutter/material.dart';

class Settings {
  final bool highContrast;
  final bool largeText;

  Settings({required this.highContrast, required this.largeText});
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final ValueNotifier<Settings> settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Settings', style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        ValueListenableBuilder<Settings>(
          valueListenable: settings,
          builder: (context, current, _) {
            return Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('High contrast'),
                  value: current.highContrast,
                  onChanged: (value) => settings.value = Settings(
                    highContrast: value,
                    largeText: current.largeText,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Large text'),
                  value: current.largeText,
                  onChanged: (value) => settings.value = Settings(
                    highContrast: current.highContrast,
                    largeText: value,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
