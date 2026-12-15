import 'package:flutter/material.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/chat_socket.dart';
import '../../core/services/notification_service.dart';
import '../bookings/bookings_page.dart';
import '../client/discover_page.dart';
import '../console/console_page.dart';
import '../profile/profile_page.dart';
import '../provider/provider_dashboard_page.dart';
import '../provider/work_posts_page.dart';
import '../support/support_page.dart';

class RoleShell extends StatefulWidget {
  const RoleShell({super.key});

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Register this device for push once the session is available. The
    // service is idempotent and catches missing Firebase configuration.
    NotificationService.initialise();
    // Keep one authenticated realtime connection for chat and in-app events.
    ChatSocket.instance.connect();
  }

  @override
  void dispose() {
    ChatSocket.instance.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.user!;
    final tabs = _tabsFor(user.role);

    if (_index >= tabs.length) _index = 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _index,
        children: tabs.map((tab) => tab.builder()).toList(growable: false),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            backgroundColor: Colors.white,
            indicatorColor: AppColors.secondary,
            height: 66,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              for (final tab in tabs)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.icon, color: AppColors.primary),
                  label: tab.label,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<_Tab> _tabsFor(String role) {
    switch (role) {
      case 'provider':
        return const [
          _Tab('Home', Icons.dashboard_outlined, _providerDashboard),
          _Tab('Bookings', Icons.calendar_month_outlined, _bookings),
          _Tab('Work posts', Icons.photo_library_outlined, _workPosts),
          _Tab('Support', Icons.support_agent_outlined, _support),
          _Tab('Profile', Icons.person_outline, _profile),
        ];
      case 'support_agent':
        return const [
          _Tab('Issues', Icons.support_agent_outlined, _support),
          _Tab('Console', Icons.insights_outlined, _console),
          _Tab('Profile', Icons.person_outline, _profile),
        ];
      case 'administrator':
        return const [
          _Tab('Console', Icons.admin_panel_settings_outlined, _console),
          _Tab('Issues', Icons.report_outlined, _support),
          _Tab('Profile', Icons.person_outline, _profile),
        ];
      case 'client':
      default:
        return const [
          _Tab('Discover', Icons.travel_explore_outlined, _discover),
          _Tab('Bookings', Icons.calendar_month_outlined, _bookings),
          _Tab('Support', Icons.support_agent_outlined, _support),
          _Tab('Profile', Icons.person_outline, _profile),
        ];
    }
  }
}

class _Tab {
  final String label;
  final IconData icon;
  final Widget Function() builder;

  const _Tab(this.label, this.icon, this.builder);
}

Widget _discover() => const DiscoverPage();
Widget _bookings() => const BookingsPage();
Widget _support() => const SupportPage();
Widget _profile() => const ProfilePage();
Widget _providerDashboard() => const ProviderDashboardPage();
Widget _workPosts() => const WorkPostsPage();
Widget _console() => const ConsolePage();
