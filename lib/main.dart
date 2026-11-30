import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_loading_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/services/firebase_notification_service.dart';
import 'core/providers/locale_provider.dart';
import 'core/services/onboarding_service.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';
import 'features/auth/presentation/pages/root_page.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'package:servicebook/features/orders/presentation/pages/payment_success_page.dart';
import 'package:servicebook/widgets/shared/force_update_page.dart';
import 'package:servicebook/widgets/shared/whats_new_dialog.dart';
import 'core/services/update_service.dart';

import 'package:servicebook/firebase_options.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Firebase with platform-specific options
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Initialize notifications without blocking the main boot flow
    FirebaseNotificationService.initialize().catchError((e) {
      debugPrint('Firebase Notification Init Error: $e');
    });
  } catch (e) {
    debugPrint('Firebase Init Error: $e');
  }

  // Initialize Supabase
  try {
    await Supabase.initialize(
      url: 'https://egullnxmzmkbhtksjglu.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVndWxsbnhtem1rYmh0a3NqZ2x1Iiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3MDc2MDM5MiwiZXhwIjoyMDg2MzM2MzkyfQ.XlEex4UmZcXxOrp5f95SyHs9Mdy3szmxLeAFqOufblE',
    );
  } catch (e) {
    debugPrint('Supabase init error: $e');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'ServiceBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: locale,
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('am')],
      onGenerateRoute: (settings) {
        if (settings.name == '/payment-success') {
          return MaterialPageRoute(builder: (_) => const PaymentSuccessPage());
        }
        if (settings.name == '/login') {
          return MaterialPageRoute(builder: (_) => const AuthPage());
        }
        return null; // Fallback to home/RootPage
      },
      home: FutureBuilder<Map<String, dynamic>>(
        future: _getInitialData(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            FlutterNativeSplash.remove();
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Initialization Error',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => main(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.waiting) {
            FlutterNativeSplash.remove();
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingScreen();
          }

          final data =
              snapshot.data ??
              {'hasSeenOnboarding': false, 'isAuthenticated': false};

          final updateInfo = data['updateInfo'] as UpdateInfo?;
          if (updateInfo != null) {
            FlutterNativeSplash.remove();
            return ForceUpdatePage(
              latestVersion: updateInfo.latestVersion,
              releaseTitle: updateInfo.releaseTitle,
              releaseNotes: updateInfo.releaseNotes,
              downloadUrl: updateInfo.downloadUrl,
            );
          }

          final whatsNewNotes = data['whatsNewNotes'] as String?;
          final hasSeenOnboarding = data['hasSeenOnboarding'] ?? false;
          final isAuthenticated = data['isAuthenticated'] ?? false;

          Widget page;
          if (!hasSeenOnboarding && isAuthenticated) {
            page = const OnboardingPage();
          } else {
            page = const RootPage();
          }

          if (whatsNewNotes != null) {
            return _WhatsNewGate(notes: whatsNewNotes, child: page);
          }

          return page;
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _getInitialData() async {
    final results = await Future.wait([
      OnboardingService.hasSeenOnboarding(),
      UpdateService.checkForUpdate(),
      UpdateService.getWhatsNewReleaseNotes(),
    ]);
    return {
      'hasSeenOnboarding': results[0],
      'updateInfo': results[1],
      'whatsNewNotes': results[2],
    };
  }
}

class _WhatsNewGate extends StatefulWidget {
  final String notes;
  final Widget child;

  const _WhatsNewGate({required this.notes, required this.child});

  @override
  State<_WhatsNewGate> createState() => _WhatsNewGateState();
}

class _WhatsNewGateState extends State<_WhatsNewGate> {
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shown && widget.notes.isNotEmpty) {
      _shown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => WhatsNewDialog(releaseNotes: widget.notes),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
