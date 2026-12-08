import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unclear/screens/auth_screen.dart';
import 'package:unclear/screens/home/explore_screen.dart';
import 'package:unclear/screens/home/friends_screen.dart';
import 'package:unclear/screens/home/post_screen.dart';
import 'package:unclear/screens/home/settings_screen.dart';
import 'package:unclear/widgets/app_bar.dart';
import 'package:unclear/widgets/navigation.dart';
import 'package:unclear/screens/home/layout.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

/// Rebuilds the router (and therefore re-runs its redirect) whenever the
/// Firebase auth state changes.
class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthService _authService = AuthService();
  late final _AuthStateListenable _authStateListenable = _AuthStateListenable(
    _authService.authStateChanges,
  );
  final ValueNotifier<Settings> _settings = ValueNotifier(
    Settings(highContrast: false, largeText: false, darkMode: true),
  );

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onHighContrastChanged);
  }

  void _onHighContrastChanged() => setState(() {});

  Future<void> _signOut(BuildContext context) async {
    try {
      await _authService.signOut();
    } on FirebaseAuthException catch (exception) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(authErrorMessage(exception))));
      }
    }
  }

  late final GoRouter _router = GoRouter(
    initialLocation: '/',
    refreshListenable: _authStateListenable,
    redirect: (context, state) {
      final loggedIn = _authService.currentUser != null;
      final onAuthPage = state.matchedLocation == '/auth';

      if (!loggedIn) {
        if (onAuthPage) {
          return null;
        } else {
          return "/auth";
        }
      }

      if (onAuthPage) {
        return '/home/explore';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/home/explore'),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      ShellRoute(
        builder: (context, state, child) {
          final index = switch (state.matchedLocation) {
            '/home/post' => 1,
            '/home/friends' => 2,
            '/home/settings' => 3,
            _ => 0,
          };

          final verticalDisplay = UnclearNavigation.isVertical(context);
          final content = HomeLayout(child: child);
          final navigation = UnclearNavigation(
            selectedIndex: index,
            onDestinationSelected: (value) {
              context.go(switch (value) {
                1 => '/home/post',
                2 => '/home/friends',
                3 => '/home/settings',
                _ => '/home/explore',
              });
            },
          );

          return Scaffold(
            appBar: UnclearAppBar(onSignOut: () => _signOut(context)),
            // on horizontal displays we have the navigation as part of the body
            // on vertical displays we have navigation as part of bottom nav bar
            body: verticalDisplay
                ? content
                : Row(
                    children: [
                      navigation,
                      Expanded(child: content),
                    ],
                  ),
            bottomNavigationBar: verticalDisplay ? navigation : null,
          );
        },
        routes: [
          GoRoute(
            path: '/home/explore',
            builder: (context, state) => ExploreScreen(),
          ),
          GoRoute(
            path: '/home/post',
            builder: (context, state) => PostScreen(),
          ),
          GoRoute(
            path: '/home/friends',
            builder: (context, state) => FriendsScreen(),
          ),
          GoRoute(
            path: '/home/settings',
            builder: (context, state) => SettingsScreen(settings: _settings),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Page not found'))),
  );

  @override
  void dispose() {
    _router.dispose();
    _authStateListenable.dispose();
    _settings.removeListener(_onHighContrastChanged);
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _settings.value.darkMode
        ? Brightness.dark
        : Brightness.light;
    final fontScaling = _settings.value.largeText ? 1.5 : 1.0;

    return MaterialApp.router(
      title: 'Unclear',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: brightness,
          contrastLevel: _settings.value.highContrast ? 1.0 : 0.0,
        ),
        // Based on: https://docs.flutter.dev/cookbook/design/themes
        textTheme: TextTheme(
          displayLarge: GoogleFonts.mirandaSans(
            fontSize: 72 * fontScaling,
            fontWeight: FontWeight.bold,
          ),
          displaySmall: GoogleFonts.mirandaSans(fontSize: 12 * fontScaling),

          titleLarge: GoogleFonts.redHatDisplay(
            fontSize: 30 * fontScaling,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: GoogleFonts.redHatDisplay(fontSize: 16 * fontScaling),
          titleSmall: GoogleFonts.redHatDisplay(fontSize: 14 * fontScaling),

          bodyLarge: GoogleFonts.mirandaSans(fontSize: 16 * fontScaling),
          bodyMedium: GoogleFonts.mirandaSans(fontSize: 14 * fontScaling),
          bodySmall: GoogleFonts.mirandaSans(fontSize: 12 * fontScaling),

          labelMedium: GoogleFonts.mirandaSans(fontSize: 14 * fontScaling),
          labelSmall: GoogleFonts.mirandaSans(fontSize: 12 * fontScaling),
        ),
        brightness: brightness,
        inputDecorationTheme: const InputDecorationThemeData(
          border: OutlineInputBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      ),
      routerConfig: _router,
    );
  }
}
