// lib/screens/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../app_routes.dart';
import '../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;
  Timer? _fallbackTimer;
  bool _didNavigate = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.8, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();

    // Always leave splash even if auth/network gets stuck.
    _fallbackTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && !_didNavigate) {
        _safeGo(AppRoutes.pin);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigate();
    });
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    try {
      debugPrint('[Splash] _navigate start');
      await Future.delayed(const Duration(milliseconds: 2000));
      if (!mounted) return;

      final auth = context.read<AuthProvider>();
      debugPrint('[Splash] got AuthProvider');

      // Initialize auth safely with timeout
      await auth.init().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('[Splash] auth.init timeout');
          // If auth init times out, continue anyway
          return;
        },
      );
      debugPrint('[Splash] auth.init done');

      if (!mounted) return;

      // Sign in anonymously if not logged in (with timeout)
      if (!auth.isLoggedIn) {
        debugPrint('[Splash] signInAnonymously start');
        await auth.signInAnonymously().timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            debugPrint('[Splash] signInAnonymously timeout');
            // If sign in times out, continue to PIN screen
            return false;
          },
        );
        debugPrint('[Splash] signInAnonymously done');
      }

      if (!mounted) return;

      // Navigate based on authentication status
      // Use GoRouter navigation to stay aligned with MaterialApp.router.
      if (auth.pinVerified) {
        debugPrint('[Splash] navigating home');
        _safeGo(AppRoutes.home);
      } else {
        debugPrint('[Splash] navigating pin');
        _safeGo(AppRoutes.pin);
      }
    } catch (e) {
      // If there's any error, default to PIN screen.
      debugPrint('[Splash] error: $e');
      _safeGo(AppRoutes.pin);
    }
  }

  void _safeGo(String route) {
    if (!mounted || _didNavigate) return;
    debugPrint('[Splash] _safeGo $route');
    _didNavigate = true;
    _fallbackTimer?.cancel();
    context.go(route);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.bgLight, const Color(0xFFFFF3E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.42),
                          blurRadius: 32,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: const Center(
                        child: Text('✈️', style: TextStyle(fontSize: 46))),
                  ),
                  const SizedBox(height: 20),
                  const Text('YuviVoyage',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: Color(0xFF1C1C1E),
                      )),
                  const SizedBox(height: 6),
                  Text('Your World. Your Journey.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.text2Light,
                      )),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 100,
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: const LinearProgressIndicator(
                        backgroundColor: Color(0xFFE5E5EA),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.accent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
