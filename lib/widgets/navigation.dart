import 'package:flutter/material.dart';

class UnclearNavigation extends StatelessWidget {
  const UnclearNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    NavigationDestination(icon: Icon(Icons.explore), label: 'Explore'),
    NavigationDestination(icon: Icon(Icons.add_a_photo), label: 'Post'),
    NavigationDestination(icon: Icon(Icons.person_outline), label: 'Friends'),
    NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
  ];

  /// Whether the display is taller than it is wide.
  static bool isVertical(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width < size.height;
  }

  @override
  Widget build(BuildContext context) {
    if (isVertical(context)) {
      return NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: _destinations,
      );
    } else {
      return NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        scrollable: true,
        labelType: NavigationRailLabelType.all,
        destinations: _destinations
            .map(
              (t) =>
                  NavigationRailDestination(icon: t.icon, label: Text(t.label)),
            )
            .toList(),
      );
    }
  }
}
