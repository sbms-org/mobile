import 'api_client.dart';

/// Helpers for endpoints that return either a bare list or a `{data|items}`
/// collection.
class SbmsApi {
  SbmsApi._();

  static final ApiClient _client = ApiClient.instance;

  static List<Map<String, dynamic>> asList(dynamic value) {
    dynamic source = value;
    if (source is Map) {
      source = source['data'] ?? source['items'] ?? source['rows'];
    }
    if (source is List) {
      return source
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const [];
  }

  static Map<String, dynamic> asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }

  // -------------------------------------------------------------------------
  // Discovery and catalog
  // -------------------------------------------------------------------------

  static Future<List<Map<String, dynamic>>> categories() async {
    final data = await _client.get('/categories', auth: false);
    return asList(data);
  }

  /// Curated service types, optionally scoped to a category.
  static Future<List<Map<String, dynamic>>> serviceTypes({
    String? categoryId,
  }) async {
    final data = await _client.get('/service-types', auth: false, query: {
      if (categoryId != null) 'category_id': categoryId,
    });
    return asList(data);
  }

  /// Public MapTiler configuration (key, style and raster tile URLs).
  static Future<Map<String, dynamic>> mapConfig() async {
    return asMap(await _client.get('/config/maps', auth: false));
  }

  static Future<List<Map<String, dynamic>>> searchProviders({
    String? categoryId,
    double? lat,
    double? lng,
    double? radiusKm,
    double? minRating,
    bool? availableOnly,
  }) async {
    final data = await _client.get('/providers', query: {
      if (categoryId != null) 'category_id': categoryId,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (radiusKm != null) 'radius_km': radiusKm,
      if (minRating != null) 'min_rating': minRating,
      if (availableOnly == true) 'is_available': 'true',
      'limit': 50,
    });
    return asList(data);
  }

  static Future<Map<String, dynamic>> providerProfile(String id) async {
    return asMap(await _client.get('/providers/$id'));
  }

  /// Published client reviews for a provider profile, newest first.
  static Future<Map<String, dynamic>> providerReviews(
    String id, {
    int limit = 200,
  }) async {
    return asMap(await _client.get('/providers/$id/reviews', query: {
      'limit': limit,
    }));
  }

  /// Cached AI summary. Returns null when none has been generated yet.
  static Future<Map<String, dynamic>?> providerReviewSummary(String id) async {
    try {
      return asMap(await _client.get('/reviews/summaries/$id'));
    } on ApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createProviderReviewSummary(
    String id,
  ) async {
    return asMap(await _client.post('/reviews/summaries/$id'));
  }

  static Future<Map<String, dynamic>> refreshProviderReviewSummary(
    String id, {
    bool force = true,
  }) async {
    return asMap(await _client.put('/reviews/summaries/$id', body: {
      'force': force,
    }));
  }

  static Future<Map<String, dynamic>> myProviderProfile() async {
    return asMap(await _client.get('/me/provider-profile'));
  }

  static Future<Map<String, dynamic>> providerStats() async {
    return asMap(await _client.get('/me/provider-stats'));
  }

  static Future<List<Map<String, dynamic>>> myBadges() async {
    return asList(await _client.get('/me/badges'));
  }

  static Future<List<Map<String, dynamic>>> myVerifications() async {
    return asList(await _client.get('/verifications/me'));
  }

  static Future<Map<String, dynamic>> saveProviderProfile(
    Map<String, dynamic> body,
  ) async {
    return asMap(await _client.put('/me/provider-profile', body: body));
  }

  static Future<List<Map<String, dynamic>>> services({
    String? providerId,
    String? categoryId,
  }) async {
    final data = await _client.get('/services', query: {
      if (providerId != null) 'provider_id': providerId,
      if (categoryId != null) 'category_id': categoryId,
      'limit': 50,
    });
    return asList(data);
  }

  static Future<Map<String, dynamic>> serviceDetail(String id) async {
    return asMap(await _client.get('/services/$id'));
  }

  static Future<Map<String, dynamic>> createService(
    Map<String, dynamic> body,
  ) async {
    return asMap(await _client.post('/services', body: body));
  }

  // -------------------------------------------------------------------------
  // Bookings and engagement
  // -------------------------------------------------------------------------

  static Future<Map<String, dynamic>> bookings({String? status}) async {
    final data = await _client.get('/bookings', query: {
      if (status != null && status.isNotEmpty) 'status': status,
      'limit': 50,
    });
    return asMap(data);
  }

  static Future<Map<String, dynamic>> booking(String id) async {
    return asMap(await _client.get('/bookings/$id'));
  }

  static Future<List<Map<String, dynamic>>> bookingActions(String id) async {
    final data = await _client.get('/bookings/$id/available-actions');
    if (data is Map && data['actions'] is List) {
      return (data['actions'] as List)
          .map((action) => {'action': action.toString()})
          .toList();
    }
    return asList(data);
  }

  static Future<List<Map<String, dynamic>>> bookingTimeline(String id) async {
    return asList(await _client.get('/bookings/$id/timeline'));
  }

  static Future<List<Map<String, dynamic>>> bookingOffers(String id) async {
    return asList(await _client.get('/bookings/$id/offers'));
  }

  static Future<void> createOffer(String bookingId, int amountMinor,
      {String? message}) async {
    await _client.post('/bookings/$bookingId/offers', body: {
      'amount_minor': amountMinor,
      if (message != null && message.isNotEmpty) 'message': message,
    });
  }

  static Future<Map<String, dynamic>> createBooking(Map<String, dynamic> body) async {
    return asMap(await _client.post(
      '/bookings',
      body: body,
      idempotent: true,
    ));
  }

  static Future<void> bookingAction(
    String id,
    String action, {
    Map<String, dynamic> body = const {},
  }) async {
    await _client.post('/bookings/$id/$action', body: body);
  }

  static Future<Map<String, dynamic>> generateCheckInCode(
    String bookingId,
    String type,
  ) async {
    return asMap(await _client.post(
      '/bookings/$bookingId/check-in-codes',
      body: {'type': type},
    ));
  }

  static Future<void> checkIn(
    String bookingId, {
    required String type,
    required String code,
    double? lat,
    double? lng,
  }) async {
    await _client.post('/bookings/$bookingId/check-ins', body: {
      'type': type,
      'code': code,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    });
  }

  static Future<void> shareLocation(
    String bookingId, {
    required double lat,
    required double lng,
    double? accuracyM,
  }) async {
    await _client.post('/bookings/$bookingId/location-shares', body: {
      'lat': lat,
      'lng': lng,
      if (accuracyM != null) 'accuracy_m': accuracyM,
    });
  }

  static Future<List<Map<String, dynamic>>> suggestedPlaces(String bookingId) async {
    return asList(await _client.get('/bookings/$bookingId/suggested-meeting-places'));
  }

  static Future<List<Map<String, dynamic>>> bookingReviews(
    String bookingId,
  ) async {
    return asList(await _client.get('/bookings/$bookingId/reviews'));
  }

  static Future<Map<String, dynamic>> createBookingReview(
    String bookingId, {
    required int rating,
    String? comment,
  }) async {
    return asMap(await _client.post(
      '/bookings/$bookingId/reviews',
      body: {
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
      },
    ));
  }

  /// Reviews that other people wrote about the signed-in user.
  static Future<List<Map<String, dynamic>>> receivedReviews() async {
    return asList(await _client.get('/me/reviews'));
  }

  // -------------------------------------------------------------------------
  // Consent
  // -------------------------------------------------------------------------

  /// Pending and past consent decisions for work posts that use the viewer's
  /// completed bookings.
  static Future<List<Map<String, dynamic>>> myConsents({String? status}) async {
    final data = await _client.get('/me/consents', query: {
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return asList(data);
  }

  /// A consent with the work-post media the client is approving.
  static Future<Map<String, dynamic>> consent(String id) async {
    return asMap(await _client.get('/consents/$id'));
  }

  static Future<void> decideConsent(String id, String decision) async {
    await _client.post(
      '/consents/$id/decide',
      body: {'decision': decision},
    );
  }

  static Future<void> withdrawConsent(String id) async {
    await _client.post('/consents/$id/withdraw', body: const {});
  }

  // -------------------------------------------------------------------------
  // Work posts
  // -------------------------------------------------------------------------

  static Future<List<Map<String, dynamic>>> workPosts({
    String? categoryId,
    String? providerId,
  }) async {
    final data = await _client.get('/work-posts', query: {
      if (categoryId != null) 'category_id': categoryId,
      if (providerId != null) 'provider_id': providerId,
      'limit': 30,
    });
    return asList(data);
  }

  static Future<List<Map<String, dynamic>>> myWorkPosts() async {
    final data = await _client.get('/me/work-posts', query: {'limit': 100});
    return asList(data);
  }

  static Future<Map<String, dynamic>> createWorkPost(Map<String, dynamic> body) async {
    return asMap(await _client.post('/work-posts', body: body));
  }

  static Future<Map<String, dynamic>> workPost(String id) async {
    return asMap(await _client.get('/work-posts/$id'));
  }

  static Future<Map<String, dynamic>> updateWorkPost(
    String id,
    Map<String, dynamic> body,
  ) async {
    return asMap(await _client.patch('/work-posts/$id', body: body));
  }

  static Future<void> deleteWorkPost(String id) async {
    await _client.delete('/work-posts/$id');
  }

  static Future<void> publishWorkPost(String id) async {
    await _client.post('/work-posts/$id/publish', body: const {});
  }

  static Future<void> hideWorkPost(String id) async {
    await _client.post('/work-posts/$id/hide', body: const {});
  }

  static Future<void> unhideWorkPost(String id) async {
    await _client.post('/work-posts/$id/unhide', body: const {});
  }

  static Future<void> requestWorkPostConsent(String id) async {
    await _client.post('/work-posts/$id/request-consent', body: const {});
  }

  /// Uploads one work-post media file and returns its `public_url`.
  static Future<String> uploadWorkPostMedia({
    required List<int> bytes,
    required String filename,
    required String mimeType,
  }) async {
    final data = await _client.postMultipart(
      '/uploads/direct',
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
      fields: const {'purpose': 'work_post'},
    );
    final url = asMap(data)['public_url']?.toString();
    if (url == null || url.isEmpty) {
      throw ApiException('Upload did not return a public URL.');
    }
    return url;
  }

  static Future<void> addWorkPostMedia(
    String postId,
    List<Map<String, dynamic>> items,
  ) async {
    await _client.post('/work-posts/$postId/media', body: {'items': items});
  }

  static Future<void> removeWorkPostMedia(
    String postId,
    String mediaId,
  ) async {
    await _client.delete('/work-posts/$postId/media/$mediaId');
  }

  // -------------------------------------------------------------------------
  // Support, reports and safety
  // -------------------------------------------------------------------------

  static Future<Map<String, dynamic>> issues({String? status}) async {
    final data = await _client.get('/issues', query: {
      if (status != null && status.isNotEmpty) 'status': status,
      'limit': 50,
    });
    return asMap(data);
  }

  static Future<Map<String, dynamic>> issue(String id) async {
    return asMap(await _client.get('/issues/$id'));
  }

  static Future<Map<String, dynamic>> createIssue(Map<String, dynamic> body) async {
    return asMap(await _client.post('/issues', body: body));
  }

  static Future<List<Map<String, dynamic>>> issueMessages(String id) async {
    return asList(await _client.get('/issues/$id/messages'));
  }

  static Future<void> addIssueMessage(
    String id,
    String content, {
    bool internal = false,
  }) async {
    await _client.post('/issues/$id/messages', body: {
      'content': content,
      if (internal) 'visibility': 'internal',
    });
  }

  static Future<void> closeIssue(String id) async {
    await _client.post('/issues/$id/close', body: const {});
  }

  static Future<void> reopenIssue(String id) async {
    await _client.post('/issues/$id/reopen', body: const {});
  }

  static Future<List<Map<String, dynamic>>> myReports() async {
    return asList(await _client.get('/reports/me'));
  }

  static Future<void> createReport(Map<String, dynamic> body) async {
    await _client.post('/reports', body: body);
  }

  static Future<List<Map<String, dynamic>>> trustedContacts() async {
    return asList(await _client.get('/trusted-contacts'));
  }

  static Future<void> triggerSos(Map<String, dynamic> body) async {
    await _client.post('/sos', body: body);
  }

  // -------------------------------------------------------------------------
  // Communication
  // -------------------------------------------------------------------------

  static Future<List<Map<String, dynamic>>> conversations() async {
    return asList(await _client.get('/conversations'));
  }

  static Future<Map<String, dynamic>> conversation(String id) async {
    return asMap(await _client.get('/conversations/$id'));
  }

  static Future<Map<String, dynamic>> createConversation({
    required String contextType,
    required String contextId,
  }) async {
    return asMap(await _client.post('/conversations', body: {
      'context_type': contextType,
      'context_id': contextId,
    }));
  }

  static Future<Map<String, dynamic>> messagePage(
    String conversationId, {
    String? beforeId,
    String? afterId,
    int limit = 30,
  }) async {
    return asMap(await _client.get(
      '/conversations/$conversationId/messages',
      query: {
        if (beforeId != null) 'before_id': beforeId,
        if (afterId != null) 'after_id': afterId,
        'limit': limit,
      },
    ));
  }

  static Future<Map<String, dynamic>> sendMessage(
    String conversationId, {
    String? content,
    String? mediaUrl,
    String? mediaType,
  }) async {
    return asMap(await _client.post(
      '/conversations/$conversationId/messages',
      body: {
        if (content != null && content.isNotEmpty) 'body': content,
        if (mediaUrl != null) 'media_url': mediaUrl,
        if (mediaType != null) 'media_type': mediaType,
      },
    ));
  }

  static Future<Map<String, dynamic>> editMessage(
    String conversationId,
    String messageId,
    String content,
  ) async {
    return asMap(await _client.patch(
      '/conversations/$conversationId/messages/$messageId',
      body: {'content': content},
    ));
  }

  static Future<void> deleteMessage(
    String conversationId,
    String messageId,
  ) async {
    await _client.delete(
      '/conversations/$conversationId/messages/$messageId',
    );
  }

  static Future<void> markConversationRead(
    String conversationId, {
    String? messageId,
  }) async {
    await _client.post(
      '/conversations/$conversationId/read',
      body: {if (messageId != null) 'last_read_message_id': messageId},
    );
  }

  static Future<List<Map<String, dynamic>>> notifications() async {
    final data = await _client.get('/notifications');
    return asList(data);
  }

  static Future<void> markNotificationRead(String id) async {
    await _client.patch('/notifications/$id/read', body: const {});
  }

  static Future<void> markAllNotificationsRead() async {
    await _client.post('/notifications/read-all', body: const {});
  }

  static Future<Map<String, dynamic>> notificationPreferences() async {
    return asMap(await _client.get('/notification-preferences'));
  }

  static Future<void> saveNotificationPreferences(Map<String, dynamic> body) async {
    await _client.put('/notification-preferences', body: body);
  }

  static Future<void> registerDevice({
    required String pushToken,
    required String platform,
    String? appVersion,
  }) async {
    await _client.post('/devices', body: {
      'push_token': pushToken,
      'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
    });
  }

  // -------------------------------------------------------------------------
  // Administration (read surfaces used by the mobile console)
  // -------------------------------------------------------------------------

  static Future<Map<String, dynamic>> adminDashboard() async {
    return asMap(await _client.get('/admin/dashboard'));
  }

  static Future<List<Map<String, dynamic>>> adminVerifications({String? status}) async {
    return asList(await _client.get('/admin/verifications', query: {
      if (status != null && status.isNotEmpty) 'status': status,
    }));
  }

  static Future<void> decideVerification(
    String id, {
    required bool approve,
    String? reason,
    int? levelGranted,
  }) async {
    await _client.post(
      '/admin/verifications/$id/${approve ? 'approve' : 'reject'}',
      body: approve
          ? {if (levelGranted != null) 'level_granted': levelGranted}
          : {
              'rejection_reason': reason ?? 'Does not meet requirements',
            },
    );
  }

  static Future<List<Map<String, dynamic>>> adminReports({String? status}) async {
    return asList(await _client.get('/admin/reports', query: {
      if (status != null && status.isNotEmpty) 'status': status,
    }));
  }

  static Future<Map<String, dynamic>> adminVerification(String id) async {
    return asMap(await _client.get('/admin/verifications/$id'));
  }

  static Future<void> updateAdminReport(
    String id, {
    String? status,
    String? outcome,
  }) async {
    await _client.patch('/admin/reports/$id', body: {
      if (status != null) 'status': status,
      if (outcome != null) 'outcome': outcome,
    });
  }

  static Future<List<Map<String, dynamic>>> adminIssues({String? status}) async {
    final data = await _client.get('/issues', query: {
      if (status != null && status.isNotEmpty) 'status': status,
      'limit': 50,
    });
    return asList(data);
  }

  static Future<void> updateIssue(
    String id, {
    String? status,
    String? priority,
    String? assignedTo,
  }) async {
    await _client.patch('/issues/$id', body: {
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (assignedTo != null) 'assigned_to': assignedTo,
    });
  }
}
