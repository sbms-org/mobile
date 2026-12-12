import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';

/// Client-side inbox for work posts a provider wants to publish using photos
/// or video from the client's completed booking.
class ConsentRequestsPage extends StatefulWidget {
  const ConsentRequestsPage({super.key});

  @override
  State<ConsentRequestsPage> createState() => _ConsentRequestsPageState();
}

class _ConsentRequestsPageState extends State<ConsentRequestsPage> {
  List<Map<String, dynamic>> _consents = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final consents = await SbmsApi.myConsents();
      if (!mounted) return;
      setState(() => _consents = consents);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(Map<String, dynamic> consent) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ConsentDecisionPage(consentId: consent['id'].toString()),
      ),
    );
    if (changed == true) await _load();
  }

  Future<void> _withdraw(Map<String, dynamic> consent) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw consent?'),
        content: const Text(
          'The provider will no longer be able to publish this work post with your booking media.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep consent'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await SbmsApi.withdrawConsent(consent['id'].toString());
      if (!mounted) return;
      showAppSnack(context, 'Consent withdrawn');
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _consents
        .where((consent) => consent['decision'] == 'pending')
        .length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consent requests'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const LoadingView()
            : _error != null
                ? ErrorView(message: _error!, onRetry: _load)
                : _consents.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
                        children: const [
                          EmptyState(
                            icon: Icons.privacy_tip_outlined,
                            title: 'No consent requests',
                            message:
                                'When a provider asks to publish a work post using photos from your completed booking, the request appears here.',
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                        children: [
                          if (pending > 0) ...[
                            AppCard(
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.notifications_active_outlined,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '$pending request${pending == 1 ? '' : 's'} waiting for your decision.',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          for (final consent in _consents) ...[
                            _ConsentCard(
                              consent: consent,
                              onOpen: () => _open(consent),
                              onWithdraw: () => _withdraw(consent),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
      ),
    );
  }
}

class ConsentDecisionPage extends StatefulWidget {
  final String consentId;

  const ConsentDecisionPage({super.key, required this.consentId});

  @override
  State<ConsentDecisionPage> createState() => _ConsentDecisionPageState();
}

class _ConsentDecisionPageState extends State<ConsentDecisionPage> {
  Map<String, dynamic>? _consent;
  bool _loading = true;
  bool _deciding = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final consent = await SbmsApi.consent(widget.consentId);
      if (!mounted) return;
      setState(() => _consent = consent);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decide(String decision) async {
    setState(() => _deciding = true);
    try {
      await SbmsApi.decideConsent(widget.consentId, decision);
      if (!mounted) return;
      showAppSnack(
        context,
        decision == 'declined'
            ? 'Consent declined'
            : 'Consent granted. The provider can publish this post.',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (_isStaleConsent(error)) {
        _leaveAfterStaleConsent();
      } else {
        showActionError(context, error);
      }
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _deciding = false);
    }
  }

  Future<void> _withdraw() async {
    setState(() => _deciding = true);
    try {
      await SbmsApi.withdrawConsent(widget.consentId);
      if (!mounted) return;
      showAppSnack(context, 'Consent withdrawn');
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (_isStaleConsent(error)) {
        _leaveAfterStaleConsent();
      } else {
        showActionError(context, error);
      }
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _deciding = false);
    }
  }

  /// A 404 means the request (or its post) is gone; a 409 means the request
  /// was superseded or invalidated by a media change. Either way the inbox
  /// is stale, so return to it for a fresh load instead of dead-ending here.
  bool _isStaleConsent(ApiException error) =>
      error.statusCode == 404 || error.statusCode == 409;

  void _leaveAfterStaleConsent() {
    showAppSnack(
      context,
      'This consent request is no longer available. Refreshing…',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final consent = _consent;
    final decision = consent?['decision']?.toString() ?? 'pending';
    final media = consent?['media'] is List
        ? (consent!['media'] as List).whereType<Map>().toList()
        : const <Map>[];
    final caption = consent?['caption']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Consent request')),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Use photos from your booking?',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _DecisionPill(decision: decision),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'A provider wants to publish a work post for a job you booked. Review the post below before deciding.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                          if (caption.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              caption,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                          ],
                          if (media.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            MediaStrip(media: media, height: 130),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (decision == 'pending') ...[
                      PrimaryButton(
                        label: 'Allow',
                        loading: _deciding,
                        onPressed: () => _decide('granted'),
                      ),
                      const SizedBox(height: 8),
                      SecondaryButton(
                        label: 'Allow with limits',
                        onPressed:
                            _deciding ? null : () => _decide('limited'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _deciding ? null : () => _decide('declined'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: const Text('Decline'),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Allow lets the provider publish the post with these photos. Allow with limits keeps the post tied to your booking and still requires the provider to follow up on any extra restrictions. Declining blocks publishing. You can withdraw consent later.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ] else ...[
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _decisionTitle(decision),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _decisionMessage(decision),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (const ['granted', 'limited'].contains(decision)) ...[
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'Withdraw consent',
                          onPressed: _deciding ? null : _withdraw,
                        ),
                      ],
                    ],
                  ],
                ),
    );
  }
}

class _ConsentCard extends StatelessWidget {
  final Map<String, dynamic> consent;
  final VoidCallback onOpen;
  final VoidCallback onWithdraw;

  const _ConsentCard({
    required this.consent,
    required this.onOpen,
    required this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    final decision = consent['decision']?.toString() ?? 'pending';
    final caption = consent['caption']?.toString() ?? '';
    final pending = decision == 'pending';
    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  caption.isEmpty ? 'Work post consent' : caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _DecisionPill(decision: decision),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            dateTimeLabel(consent['decided_at'] ?? consent['created_at']),
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  pending
                      ? 'Review the work post and decide.'
                      : _decisionMessage(decision),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              if (const ['granted', 'limited'].contains(decision))
                TextButton(
                  onPressed: onWithdraw,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  child: const Text('Withdraw'),
                )
              else if (pending)
                TextButton(onPressed: onOpen, child: const Text('Review')),
            ],
          ),
        ],
      ),
    );
  }
}

class _DecisionPill extends StatelessWidget {
  final String decision;

  const _DecisionPill({required this.decision});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (decision) {
      'pending' => ('Pending', AppColors.primary),
      'granted' => ('Granted', AppColors.success),
      'limited' => ('Limited', AppColors.primary),
      'declined' => ('Declined', AppColors.error),
      'revoked' => ('Withdrawn', AppColors.textSecondary),
      _ => (decision, AppColors.textSecondary),
    };
    return StatusPill(label: label, color: color);
  }
}

String _decisionTitle(String decision) {
  switch (decision) {
    case 'granted':
      return 'You allowed this post';
    case 'limited':
      return 'You allowed this post with limits';
    case 'declined':
      return 'You declined this post';
    case 'revoked':
      return 'You withdrew consent';
    default:
      return 'Awaiting your decision';
  }
}

String _decisionMessage(String decision) {
  switch (decision) {
    case 'granted':
      return 'The provider can publish this work post with your booking media.';
    case 'limited':
      return 'The provider can publish, but the consent is recorded as limited to this booking.';
    case 'declined':
      return 'The provider cannot publish this work post with your booking media.';
    case 'revoked':
      return 'The provider can no longer publish this work post with your booking media.';
    default:
      return 'This request is waiting for your decision.';
  }
}
