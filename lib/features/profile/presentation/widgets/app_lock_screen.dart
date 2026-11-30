import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/app_lock_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class AppLockScreen extends ConsumerStatefulWidget {
  const AppLockScreen({super.key});

  @override
  ConsumerState<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends ConsumerState<AppLockScreen>
    with SingleTickerProviderStateMixin {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  String? _error;
  int _lockoutSeconds = 0;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10, end: -10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 0), weight: 1),
    ]).animate(_shakeController);
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final appLockState = ref.watch(appLockProvider);

    _checkLockout(appLockState);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'ServiceBook',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.enterPinToUnlock,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
                AnimatedBuilder(
                  animation: _shakeAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(_shakeAnimation.value, 0),
                      child: child,
                    );
                  },
                  child: Pinput(
                    controller: _pinController,
                    focusNode: _focusNode,
                    length: 4,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    obscuringCharacter: '●',
                    pinAnimationType: PinAnimationType.fade,
                    mainAxisAlignment: MainAxisAlignment.center,
                    enabled: appLockState.status != AppLockStatus.lockout,
                    defaultPinTheme: PinTheme(
                      width: 64,
                      height: 72,
                      textStyle: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _error != null
                              ? Colors.red.shade300
                              : Colors.grey.shade200,
                        ),
                      ),
                    ),
                    focusedPinTheme: PinTheme(
                      width: 64,
                      height: 72,
                      textStyle: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    submittedPinTheme: PinTheme(
                      width: 64,
                      height: 72,
                      textStyle: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                    ),
                    onCompleted: (pin) => _verifyPin(pin, l10n),
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Text(
                    _error!,
                    style: GoogleFonts.poppins(
                      color: Colors.red.shade600,
                      fontSize: 13,
                    ),
                  ),
                if (appLockState.status == AppLockStatus.lockout)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timer_outlined,
                            size: 18, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          l10n.tooManyAttempts(_lockoutSeconds),
                          style: GoogleFonts.poppins(
                            color: Colors.orange.shade700,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 40),
                Text(
                  '${l10n.appVersion}: 1.9.0',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _checkLockout(AppLockState appLockState) {
    if (appLockState.status == AppLockStatus.lockout &&
        appLockState.lockoutUntil != null) {
      final remaining = appLockState.lockoutUntil!.difference(DateTime.now());
      if (remaining.isNegative) {
        ref.read(appLockProvider.notifier).resetFailedAttempts();
        _error = null;
        _pinController.clear();
        _focusNode.requestFocus();
      } else {
        _lockoutSeconds = remaining.inSeconds;
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) setState(() {});
        });
      }
    }
  }

  Future<void> _verifyPin(String pin, L10n l10n) async {
    final success = await ref.read(appLockProvider.notifier).unlock(pin);
    if (success) {
      _error = null;
      if (mounted) {
        _focusNode.unfocus();
      }
    } else {
      _error = l10n.wrongPin;
      _pinController.clear();
      _shakeController.reset();
      _shakeController.forward();
      if (mounted) setState(() {});
    }
  }
}
