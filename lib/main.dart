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
import 'package:unclear/widgets/navigation_bar.dart';
import 'package:unclear/screens/home/layout.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';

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
            _ => 0,
          };

          return Scaffold(
            appBar: UnclearAppBar(onSignOut: () => _signOut(context)),
            body: HomeLayout(maxWidth: index == 0 ? 520 : 420, child: child),
            bottomNavigationBar: UnclearNavigationBar(
              selectedIndex: index,
              onDestinationSelected: (value) {
                context.go(switch (value) {
                  1 => '/home/post',
                  2 => '/home/friends',
                  3 => '/home/settings',
                  _ => '/home/explore',
                });
              },
            ),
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
            builder: (context, state) => SettingsScreen(),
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const brightness = Brightness.dark;

    return MaterialApp.router(
      title: 'Unclear',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: brightness,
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
