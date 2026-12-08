import 'package:flutter/material.dart';
import '/services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final ValueNotifier<Settings> settings;
  final ValueChanged<Settings> onChanged;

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
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Dark mode'),
                  value: current.darkMode,
                  onChanged: (value) {
                    final updated = current.copyWith(darkMode: value);
                    settings.value = updated;
                    onChanged(updated);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.contrast),
                  title: const Text('High contrast'),
                  value: current.highContrast,
                  onChanged: (value) {
                    final updated = current.copyWith(highContrast: value);
                    settings.value = updated;
                    onChanged(updated);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.text_increase),
                  title: const Text('Large text'),
                  value: current.largeText,
                  onChanged: (value) {
                    final updated = current.copyWith(largeText: value);
                    settings.value = updated;
                    onChanged(updated);
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
