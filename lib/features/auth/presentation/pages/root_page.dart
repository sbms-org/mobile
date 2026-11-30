import 'package:servicebook/core/providers/auth_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/core/providers/app_lock_provider.dart';
import 'package:servicebook/features/public/presentation/pages/public_home_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/dashboard_page.dart';
import 'package:servicebook/features/pharmacist/presentation/pages/pending_page.dart';
import 'package:servicebook/core/providers/ui_provider.dart';
import 'package:servicebook/features/profile/presentation/widgets/app_lock_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicebook/core/utils/logger.dart';
import 'package:servicebook/widgets/shared/app_loading_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RootPage extends ConsumerStatefulWidget {
  final int initialIndex;
  const RootPage({super.key, this.initialIndex = 0});

  @override
  ConsumerState<RootPage> createState() => _RootPageState();
}

class _RootPageState extends ConsumerState<RootPage> {
  bool _appLockChecked = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _checkAppLock());
  }

  Future<void> _checkAppLock() async {
    await ref.read(appLockProvider.notifier).checkAndLock();
    if (mounted) {
      setState(() => _appLockChecked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(profileProvider);
    final appLockState = ref.watch(appLockProvider);

    if (!_appLockChecked) {
      return const AppLoadingScreen();
    }

    if (appLockState.status == AppLockStatus.locked) {
      return const AppLockScreen();
    }

    if (user == null) {
      return PublicHomePage(initialIndex: widget.initialIndex);
    }

    return profileAsync.when(
      data: (profile) {
        if (profile == null) return PublicHomePage(initialIndex: widget.initialIndex);

        if (profile.role == 'admin') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Supabase.instance.client.auth.signOut();
          });
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.admin_panel_settings, size: 80, color: Colors.red),
                    const SizedBox(height: 24),
                    Text(
                      'Access Denied',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Admins must use the admin web portal.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (profile.role == 'seller') {
          final viewMode = ref.watch(appViewModeProvider);

          if (viewMode == AppViewMode.seller) {
            final approvalStatus = profile.pharmacy?.approvalStatus ?? 'pending';

            if (approvalStatus == 'approved') {
              return const PharmacistDashboardPage();
            } else if (approvalStatus == 'pending') {
              return PharmacistPendingPage(status: approvalStatus);
            } else if (approvalStatus == 'rejected') {
              return PublicHomePage(initialIndex: widget.initialIndex);
            }
          }
        }

        return PublicHomePage(initialIndex: widget.initialIndex);
      },
      loading: () => const AppLoadingScreen(),
      error: (err, stack) {
        AppLogger.e('RootPage: Error loading profile', err, stack);
        return const PublicHomePage();
      },
    );
  }
}
