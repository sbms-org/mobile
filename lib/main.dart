import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:servicebook/core/services/secure_storage_service.dart';

import 'core/auth/auth_controller.dart';
import 'core/constants/app_colors.dart';
import 'core/services/app_info.dart';
import 'core/services/app_settings.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_page.dart';
import 'features/auth/splash_page.dart';
import 'features/shell/role_shell.dart';
import 'firebase_options.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInfo.load();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    debugPrint('Firebase is not configured for this build: $error');
  }
  runApp(const ServiceBookApp());
}

class ServiceBookApp extends StatefulWidget {
  const ServiceBookApp({super.key});

  @override
  State<ServiceBookApp> createState() => _ServiceBookAppState();
}

class _ServiceBookAppState extends State<ServiceBookApp> {
  final AuthController _auth = AuthController();
  final AppSettings _settings = AppSettings();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await _settings.load();
      await _auth.restore();
      if (_auth.isSignedIn) {
        await NotificationService.initialise();
      }
    } catch (e, st) {
      debugPrint('Bootstrap failed: $e\n$st');
      // Optionally force a clean session so the user can still reach LoginPage
      await SecureStorageService.clearSession();
      // make sure initialising becomes false
    }
  }

  @override
  void dispose() {
    _auth.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: _settings,
      child: AuthScope(
        controller: _auth,
        child: AnimatedBuilder(
          animation: _settings,
          builder: (context, _) {
            return MaterialApp(
              title: 'ServiceBook',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              locale: _settings.locale,
              supportedLocales: const [Locale('en'), Locale('am')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const _AuthGate(),
            );
          },
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (auth.initialising) return const SplashPage();
    if (!auth.isSignedIn) return const LoginPage();
    return RoleShell(key: ValueKey(auth.user!.role));
  }
}

/// Shared error banner used by the pre-auth screens.
class AuthErrorBanner extends StatelessWidget {
  final String? message;
  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable branded header for the auth screens.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool compact;
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = compact ? 46.0 : 58.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: logoSize,
          width: logoSize,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
          ),
          child: Icon(
            Icons.verified_user_outlined,
            color: Colors.white,
            size: compact ? 26 : 30,
          ),
        ),
        SizedBox(height: compact ? 14 : 22),
        Text(
          title,
          style: compact
              ? Theme.of(context).textTheme.headlineMedium
              : Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        SizedBox(height: compact ? 16 : 26),
      ],
    );
  }
}

/// Converts a thrown API error into a readable message for a snackbar.
String describeError(Object error) {
  final text = error.toString();
  return text
      .replaceFirst('ApiException: ', '')
      .replaceFirst('AuthException: ', '')
      .replaceFirst('Exception: ', '');
}

void showActionError(BuildContext context, Object error) {
  showAppSnack(context, describeError(error), error: true);
}
