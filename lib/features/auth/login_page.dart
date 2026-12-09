import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = AuthScope.of(context, listen: false);
    auth.clearError();
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await auth.login(
      _identifier.text.trim(),
      _password.text,
    );
    if (!ok && mounted) {
      showAppSnack(context, auth.error ?? 'Unable to sign in', error: true);
    }
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOpen = keyboardInset > 0;

    return Scaffold(
      // The form is laid out around the keyboard instead of scrolling.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: keyboardInset),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final horizontalPadding = width < 360 ? 16.0 : 24.0;
              final contentWidth =
                  math.min(440.0, width - horizontalPadding * 2);
              final isLandscape =
                  !keyboardOpen && width >= 700 && width > height;
              final compact = keyboardOpen || height < 720;
              final showSignup = !keyboardOpen;
              final showInfo = !keyboardOpen && !isLandscape && height >= 820;

              final form = _formCard(auth);
              final signup = compact ? _signupInline() : _signupCard();
              final info = _infoCard();
              final viewportPadding = EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16,
              );

              if (isLandscape) {
                final brandWidth = math.min(
                  360.0,
                  (width - horizontalPadding * 2) * 0.45,
                );
                final formWidth = math.min(
                  400.0,
                  width -
                      horizontalPadding * 2 -
                      brandWidth -
                      40,
                );
                return _Viewport(
                  padding: viewportPadding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: brandWidth,
                        child: const AuthHeader(
                          compact: true,
                          title: 'Welcome back',
                          subtitle:
                              'Sign in to manage bookings, check-ins and support in one place.',
                        ),
                      ),
                      const SizedBox(width: 40),
                      SizedBox(
                        width: formWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            form,
                            if (showSignup) ...[
                              const SizedBox(height: 12),
                              signup,
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return _Viewport(
                padding: viewportPadding,
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!keyboardOpen)
                        AuthHeader(
                          compact: compact,
                          title: 'Welcome back',
                          subtitle:
                              'Sign in to manage bookings, check-ins and support in one place.',
                        ),
                      AuthErrorBanner(message: auth.error),
                      form,
                      if (showSignup) ...[
                        SizedBox(height: compact ? 12 : 16),
                        signup,
                      ],
                      if (showInfo) ...[
                        const SizedBox(height: 16),
                        info,
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _formCard(AuthController auth) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _identifier,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Phone or email',
              prefixIcon: Icon(Icons.person_outline),
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Enter your phone or email'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) =>
                (value == null || value.isEmpty) ? 'Enter your password' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _openForgotPassword,
              child: const Text('Forgot password?'),
            ),
          ),
          PrimaryButton(
            label: 'Sign in',
            loading: auth.busy,
            onPressed: _submit,
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _signupCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            'New to ServiceBook?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Create a free client or provider account to get started.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _openRegister,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Create account'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signupInline() {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'New to ServiceBook?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton(
            onPressed: _openRegister,
            child: const Text('Create account'),
          ),
        ],
      ),
    );
  }

  Widget _infoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, size: 20, color: AppColors.primary),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Administrator and support accounts are issued by the platform; client and provider accounts can self-register.',
              style: TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centres the content in the available space and scales it down only when a
/// very short viewport (for example, a small phone with the keyboard open)
/// cannot fit it at its natural size.
class _Viewport extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _Viewport({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}
