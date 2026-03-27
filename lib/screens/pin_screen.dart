// lib/screens/pin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';
import '../providers/app_provider.dart';
import '../app_routes.dart';
import '../core/theme/app_theme.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String _confirmPin = '';
  String _stage = 'check'; // check | enter | setup | confirm
  String _error = '';
  bool _bioAvailable = false;

  final _localAuth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    debugPrint('[PinScreen] initState');
    _init();
  }

  Future<void> _init() async {
    debugPrint('[PinScreen] _init start');
    final auth = context.read<AuthProvider>();
    final hasPin = await auth.hasPin();
    setState(() => _stage = hasPin ? 'enter' : 'setup');
    debugPrint('[PinScreen] hasPin=$hasPin stage=$_stage');

    // Check biometric
    final canCheck = await _localAuth.canCheckBiometrics;
    final isSupported = await _localAuth.isDeviceSupported();
    setState(() => _bioAvailable = canCheck && isSupported);
    debugPrint('[PinScreen] biometrics available=$_bioAvailable');
  }

  String get _stageLabel {
    switch (_stage) {
      case 'setup':
        return 'Create your 4-digit PIN';
      case 'confirm':
        return 'Confirm your PIN';
      default:
        return 'Enter PIN to continue';
    }
  }

  String get _currentInput => _stage == 'confirm' ? _confirmPin : _pin;

  void _pressDigit(String d) {
    setState(() => _error = '');
    if (_stage == 'confirm') {
      if (_confirmPin.length >= 4) return;
      _confirmPin += d;
      if (_confirmPin.length == 4) {
        Future.delayed(const Duration(milliseconds: 130), _finishSetup);
      }
    } else {
      if (_pin.length >= 4) return;
      _pin += d;
      if (_pin.length == 4) {
        if (_stage == 'setup') {
          Future.delayed(const Duration(milliseconds: 130),
              () => setState(() => _stage = 'confirm'));
        } else {
          Future.delayed(const Duration(milliseconds: 130), _checkPin);
        }
      }
    }
  }

  void _delete() {
    setState(() {
      if (_stage == 'confirm') {
        if (_confirmPin.isNotEmpty)
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
      } else {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  Future<void> _checkPin() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyPin(_pin);
    if (ok) {
      if (mounted) context.go(AppRoutes.home);
    } else {
      setState(() {
        _error = 'Wrong PIN. Try again.';
        _pin = '';
      });
    }
  }

  Future<void> _finishSetup() async {
    if (_pin != _confirmPin) {
      setState(() {
        _error = 'PINs don\'t match. Start over.';
        _pin = '';
        _confirmPin = '';
        _stage = 'setup';
      });
      return;
    }
    await context.read<AuthProvider>().setPin(_pin);
    if (mounted) context.go(AppRoutes.home);
  }

  Future<void> _biometric() async {
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: 'Unlock YuviVoyage',
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (ok && mounted) {
        context.read<AuthProvider>().verifyBiometric();
        context.go(AppRoutes.home);
      }
    } catch (_) {}
  }

  Future<void> _showOtpReset() async {
    final emailCtrl = TextEditingController();
    final otpCtrl = TextEditingController();
    bool sent = false;
    final mockOtp = (1000 + (DateTime.now().millisecond % 9000)).toString();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
                  left: 20,
                  right: 20,
                  top: 20,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).cardColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 14),
                  const Text('Reset PIN',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  const Text('Enter your registered email. We\'ll send an OTP.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 18),
                  if (!sent) ...[
                    TextField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration:
                            const InputDecoration(hintText: 'your@email.com')),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: ElevatedButton(
                        onPressed: () {
                          if (emailCtrl.text.contains('@')) {
                            setState(() => sent = true);
                            debugPrint('[DEV] OTP: $mockOtp');
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('[DEV] OTP: $mockOtp')));
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent),
                        child: const Text('Send OTP',
                            style: TextStyle(color: Colors.white)),
                      )),
                    ]),
                  ] else ...[
                    TextField(
                        controller: otpCtrl,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        style: const TextStyle(
                            fontSize: 24,
                            letterSpacing: 12,
                            fontWeight: FontWeight.w800),
                        decoration: const InputDecoration(
                            hintText: '0000', counterText: '')),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'))),
                      const SizedBox(width: 8),
                      Expanded(
                          child: ElevatedButton(
                        onPressed: () async {
                          if (otpCtrl.text == mockOtp) {
                            await context.read<AuthProvider>().clearPin();
                            if (mounted) Navigator.pop(ctx);
                            setState(() {
                              _pin = '';
                              _confirmPin = '';
                              _stage = 'setup';
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Wrong OTP')));
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent),
                        child: const Text('Verify',
                            style: TextStyle(color: Colors.white)),
                      )),
                    ]),
                  ],
                ]),
              )),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('[PinScreen] build stage=$_stage');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;

    final keys = [1, 2, 3, 4, 5, 6, 7, 8, 9, null, 0, '⌫'];

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const SizedBox(height: 40),
              // Logo
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.42),
                      blurRadius: 32,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: const Center(
                    child: Text('✈️', style: TextStyle(fontSize: 44))),
              ),
              const SizedBox(height: 14),
              Text('YuviVoyage',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    color: textColor,
                  )),
              Text('Your world. Secured.',
                  style: TextStyle(fontSize: 13, color: AppColors.text2Light)),
              const SizedBox(height: 42),
              // Stage label
              Text(_stageLabel,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2Light)),
              const SizedBox(height: 22),
              // Dots
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ...List.generate(
                    4,
                    (i) => Container(
                          width: 13,
                          height: 13,
                          margin: const EdgeInsets.symmetric(horizontal: 7),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _currentInput.length > i
                                ? AppColors.accent
                                : const Color(0xFF3A3A3C),
                          ),
                        )),
              ]),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(_error,
                    style: const TextStyle(
                        color: AppColors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ],
              const SizedBox(height: 20),
              // Keypad
              SizedBox(
                width: 270,
                child: GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  crossAxisSpacing: 9,
                  mainAxisSpacing: 9,
                  physics: const NeverScrollableScrollPhysics(),
                  children: keys.map((k) {
                    if (k == null) return const SizedBox();
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        if (k == '⌫') {
                          _delete();
                        } else {
                          _pressDigit(k.toString());
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: (isDark
                              ? AppColors.cardDark
                              : AppColors.cardLight),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [AppColors.cardShadow],
                        ),
                        child: Center(
                            child: Text(k.toString(),
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ))),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              // Biometric
              if (_stage == 'enter' && _bioAvailable)
                GestureDetector(
                  onTap: _biometric,
                  child: Container(
                    width: 270,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🪪', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 8),
                        Text('Face ID / Fingerprint',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              if (_stage == 'enter') ...[
                const SizedBox(height: 14),
                TextButton(
                  onPressed: _showOtpReset,
                  child: const Text('Forgot PIN? Reset via Email',
                      style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ),
              ],
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }
}

extension on AuthProvider {
  set _pinVerified(bool value) {}
}
