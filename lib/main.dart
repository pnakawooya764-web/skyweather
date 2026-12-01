import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/supabase_service.dart';
import 'services/app_theme.dart';
import 'services/preferences_service.dart';
import 'services/app_preferences.dart';

import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/weather_details_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/about_app_screen.dart';
import 'screens/weather_map_screen.dart';
import 'screens/air_quality_screen.dart';
import 'screens/weather_alerts_screen.dart';
import 'screens/password_reset_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    /* Credentials are optional for offline preview. */
  }
  await SupabaseService.initialize();
  if (SupabaseService.client?.auth.currentUser != null) {
    try {
      final preferences = await PreferencesService().load();
      appUserPreferences.value = preferences;
      appThemeMode.value = themeModeFromPreference(preferences.theme);
    } catch (_) {
      // Theme falls back to the Figma-aligned dark presentation.
    }
  }
  SupabaseService.client?.auth.onAuthStateChange.listen((state) {
    if (state.event == AuthChangeEvent.passwordRecovery) {
      appNavigatorKey.currentState?.pushNamed('/password-reset');
    }
  });
  runApp(const SkyWeatherApp());
}

class SkyWeatherApp extends StatelessWidget {
  const SkyWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, themeMode, _) => MaterialApp(
        navigatorKey: appNavigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Sky Weather',

        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: const Color(0xFF1710A0),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1710A0),
            brightness: Brightness.light,
          ),
        ),
        themeMode: themeMode,
        darkTheme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: const Color(0xFF1710A0),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1710A0),
            brightness: Brightness.dark,
          ),
        ),
        home: const SplashScreen(),

        routes: {
          // Splash, onboarding and account screens
          '/splash': (_) => const SplashScreen(),
          '/onboarding': (_) => const OnboardingScreen(),
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/password-reset': (_) => const PasswordResetScreen(),

          // Main weather screens
          '/home': (_) => _authenticated(const HomeScreen()),
          '/search': (_) => _authenticated(const SearchScreen()),
          '/weather-details': (_) =>
              _authenticated(const WeatherDetailsScreen()),
          '/forecast': (_) => _authenticated(const ForecastScreen()),

          // Saved cities and preferences
          '/favorites': (_) => _authenticated(const FavoritesScreen()),
          '/settings': (_) => _authenticated(const SettingsScreen()),

          // Additional Figma screens
          '/profile': (_) => _authenticated(const ProfileScreen()),
          '/about-app': (_) => const AboutAppScreen(),
          '/weather-map': (_) => _authenticated(const WeatherMapScreen()),
          '/air-quality': (_) => _authenticated(const AirQualityScreen()),
          '/weather-alerts': (_) => _authenticated(const WeatherAlertsScreen()),
        },
      ),
    );
  }

  Widget _authenticated(Widget child) {
    final client = SupabaseService.client;
    if (client == null) return const LoginScreen();
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (client.auth.currentSession == null) return const LoginScreen();
        return child;
      },
    );
  }
}
