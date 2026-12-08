import 'package:flutter/material.dart';

/// Shared layout for the scrollable content of a screen.
class HomeLayout extends StatelessWidget {
  const HomeLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420),
            child: child,
          ),
        ),
      ),
    );
  }
}
