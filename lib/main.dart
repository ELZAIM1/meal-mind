import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/app_providers.dart';
import 'screens/favorites_screen.dart';
import 'screens/ai_kitchen_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'models/recipe.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MealMindApp()));
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class MealMindApp extends ConsumerStatefulWidget {
  const MealMindApp({super.key});
  @override
  ConsumerState<MealMindApp> createState() => _MealMindAppState();
}

class _MealMindAppState extends ConsumerState<MealMindApp> {
  late final GoRouter _router;
  late final ProviderSubscription<bool> _onboardingSubscription;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/onboarding',
      redirect: (context, state) {
        final complete = ref.read(onboardingCompleteProvider);
        final atOnboarding = state.matchedLocation == '/onboarding';
        if (!complete && !atOnboarding) return '/onboarding';
        if (complete && atOnboarding) return '/home';
        return null;
      },
      routes: [
        GoRoute(
            path: '/onboarding',
            builder: (context, state) => const OnboardingScreen()),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) =>
              _AppShell(location: state.matchedLocation, child: child),
          routes: [
            GoRoute(
                path: '/home', builder: (context, state) => const HomeScreen()),
            GoRoute(
                path: '/favorites',
                builder: (context, state) => const FavoritesScreen()),
            GoRoute(
                path: '/recipe/:id',
                builder: (context, state) =>
                    RecipeDetailScreen(recipeId: state.pathParameters['id']!)),
            GoRoute(
                path: '/assistant',
                builder: (context, state) => AiKitchenScreen(
                    recipe:
                        state.extra is Recipe ? state.extra as Recipe : null)),
            GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen()),
          ],
        ),
      ],
    );
    _onboardingSubscription = ref.listenManual<bool>(
      onboardingCompleteProvider,
      (_, __) => _router.refresh(),
    );
    _loadOnboarding();
  }

  Future<void> _loadOnboarding() async {
    await loadOnboardingComplete(ref);
  }

  @override
  void dispose() {
    _onboardingSubscription.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'MealMind',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        routerConfig: _router,
      );
}

ThemeData _buildTheme() {
  const seed = Color(0xFF3F6748);
  final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      surface: const Color(0xFFFAF8F2),
      secondary: const Color(0xFFB56E4E));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFFAF8F2),
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
          fontSize: 37, fontWeight: FontWeight.w700, color: Color(0xFF242C24)),
      headlineMedium: TextStyle(
          fontSize: 29, fontWeight: FontWeight.w700, color: Color(0xFF242C24)),
      titleLarge: TextStyle(
          fontSize: 21, fontWeight: FontWeight.w700, color: Color(0xFF242C24)),
      titleSmall: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF242C24)),
      bodyLarge: TextStyle(fontSize: 15, color: Color(0xFF344036)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: Color(0xFFE7E6DF))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: seed, width: 1.4)),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: seed,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700))),
    chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        side: const BorderSide(color: Color(0xFFE4E5DE)),
        selectedColor: scheme.primaryContainer,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600)),
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.location, required this.child});
  final String location;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final current = location.startsWith('/favorites')
        ? 1
        : location.startsWith('/assistant')
            ? 2
            : 0;
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
          selectedIndex: current,
          onDestinationSelected: (index) {
            context.go(index == 0
                ? '/home'
                : index == 1
                    ? '/favorites'
                    : '/assistant');
          },
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Discover'),
            NavigationDestination(
                icon: Icon(Icons.bookmark_border_rounded),
                selectedIcon: Icon(Icons.bookmark_rounded),
                label: 'Saved'),
            NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome_rounded),
                label: 'AI cook'),
          ]),
    );
  }
}
