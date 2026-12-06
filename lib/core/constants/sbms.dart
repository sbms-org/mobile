/// Revision-2 roles, permission codes and status vocabularies.
/// These mirror `api/docs/ROLES-MATRIX.md`; do not add client-only roles.
class SbmsRoles {
  static const client = 'client';
  static const provider = 'provider';
  static const supportAgent = 'support_agent';
  static const administrator = 'administrator';

  static const all = [client, provider, supportAgent, administrator];

  static String label(String? role) {
    switch (role) {
      case provider:
        return 'Provider';
      case supportAgent:
        return 'Support agent';
      case administrator:
        return 'Administrator';
      case client:
      default:
        return 'Client';
    }
  }
}

class SbmsPermissions {
  static const searchProvidersBrowseFeed = 'search_providers_browse_feed';
  static const bookService = 'book_service';
  static const manageProfileServices = 'manage_profile_services';
  static const confirmDeclineBookings = 'confirm_decline_bookings';
  static const checkInCheckOut = 'check_in_check_out';
  static const createWorkPosts = 'create_work_posts';
  static const requestConsent = 'request_consent';
  static const decideWithdrawConsent = 'decide_withdraw_consent';
  static const engagePosts = 'engage_posts';
  static const createIssuesReports = 'create_issues_reports';
  static const handleIssuesReports = 'handle_issues_reports';
  static const hideComments = 'hide_comments';
  static const moderatePostsComments = 'moderate_posts_comments';
  static const verifyProviders = 'verify_providers';
  static const viewOwnReports = 'view_own_reports';
  static const viewPlatformReports = 'view_platform_reports';
  static const configurePlatform = 'configure_platform';
  static const viewActivityLog = 'view_activity_log';
}

class BookingStatus {
  static const labels = <String, String>{
    'requested': 'Requested',
    'offered': 'Offer received',
    'confirmed': 'Confirmed',
    'on_the_way': 'On the way',
    'arrived': 'Arrived',
    'in_progress': 'In progress',
    'completed': 'Completed',
    'settled': 'Completed',
    'cancelled': 'Cancelled',
    'declined': 'Declined',
    'expired': 'Expired',
    'no_show': 'No show',
    'disputed': 'Disputed',
  };

  static String label(String? status) => labels[status] ?? _title(status);

  static bool isActive(String? status) => const [
        'requested',
        'offered',
        'confirmed',
        'on_the_way',
        'arrived',
        'in_progress',
      ].contains(status);
}

class IssueStatus {
  static const labels = <String, String>{
    'new': 'New',
    'in_review': 'In review',
    'waiting_for_user': 'Waiting for you',
    'escalated': 'Escalated',
    'resolved': 'Resolved',
    'dismissed': 'Dismissed',
    'closed': 'Closed',
    'reopened': 'Reopened',
  };

  static String label(String? status) => labels[status] ?? _title(status);
}

String _title(String? value) {
  if (value == null || value.isEmpty) return 'Unknown';
  return value
      .split('_')
      .map((part) => part.isEmpty
          ? part
          : '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}
