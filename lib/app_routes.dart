// lib/app_routes.dart
import 'package:go_router/go_router.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/pin_screen.dart';
import 'screens/home_screen.dart';
import 'screens/countries_screen.dart';
import 'screens/adventures_screen.dart';
import 'screens/diary_screen.dart';
import 'screens/people_screen.dart';
import 'screens/vault_screen.dart';
import 'screens/emergency_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/profile_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const pin = '/pin';
  static const home = '/home';
  static const countries = '/countries';
  static const adventures = '/adventures';
  static const diary = '/diary';
  static const people = '/people';
  static const vault = '/vault';
  static const emergency = '/emergency';
  static const wallet = '/wallet';
  static const profile = '/profile';

  static GoRouter? _router;

  static GoRouter router({required AuthProvider authProvider}) {
    return _router ??= GoRouter(
      initialLocation: splash,
      refreshListenable: authProvider,
      redirect: (ctx, state) {
        if (state.matchedLocation == splash) return null;
        if (!authProvider.pinVerified && state.matchedLocation != pin) return pin;
        if (authProvider.pinVerified && state.matchedLocation == pin) return home;
        return null;
      },
      routes: [
        GoRoute(path: splash, builder: (c, s) => const SplashScreen()),
        GoRoute(path: pin, builder: (c, s) => const PinScreen()),
        GoRoute(path: home, builder: (c, s) => const HomeScreen()),
        GoRoute(path: countries, builder: (c, s) => const CountriesScreen()),
        GoRoute(path: adventures, builder: (c, s) => const AdventuresScreen()),
        GoRoute(path: diary, builder: (c, s) => const DiaryScreen()),
        GoRoute(path: people, builder: (c, s) => const PeopleScreen()),
        GoRoute(path: vault, builder: (c, s) => const VaultScreen()),
        GoRoute(path: emergency, builder: (c, s) => const EmergencyScreen()),
        GoRoute(path: wallet, builder: (c, s) => const WalletScreen()),
        GoRoute(path: profile, builder: (c, s) => const ProfileScreen()),
      ],
    );
  }
}
