// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'app_routes.dart';
import 'services/firebase_service.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Firebase.initializeApp();

  // Initialize Firebase App Check
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
  );

  final local = LocalStorageService();
  await local.init();

  runApp(YuviVoyageApp(local: local));
}

class YuviVoyageApp extends StatelessWidget {
  final LocalStorageService local;

  const YuviVoyageApp({super.key, required this.local});

  @override
  Widget build(BuildContext context) {
    final fb = FirebaseService();
    final auth = AuthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(local)),
        ChangeNotifierProvider(create: (_) => AuthProvider(fb, auth, local)),
        ChangeNotifierProvider(create: (_) => CountryProvider(fb)),
        ChangeNotifierProvider(create: (_) => DiaryProvider(fb)),
        ChangeNotifierProvider(create: (_) => AdventureProvider(fb)),
        ChangeNotifierProvider(create: (_) => PeopleProvider(fb)),
        ChangeNotifierProvider(create: (_) => DocumentProvider(fb)),
        ChangeNotifierProvider(create: (_) => WalletProvider(fb)),
        ChangeNotifierProvider(create: (_) => PlannerProvider(fb)),
        ChangeNotifierProvider(create: (_) => VaultProvider(fb)),
        ChangeNotifierProvider(create: (_) => EmergencyProvider(fb)),
      ],
      child: Consumer2<ThemeProvider, AuthProvider>(
        builder: (context, theme, auth, _) {
          return MaterialApp.router(
            title: 'YuviVoyage',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: theme.themeMode,
            routerConfig: AppRoutes.router(authProvider: auth),
          );
        },
      ),
    );
  }
}
