import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/draft_store.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class CreateIssuePage extends StatefulWidget {
  final String? bookingId;
  const CreateIssuePage({super.key, this.bookingId});

  @override
  State<CreateIssuePage> createState() => _CreateIssuePageState();
}

class _CreateIssuePageState extends State<CreateIssuePage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  String _priority = 'normal';
  bool _loading = false;

  String get _draftKey => 'issue_${widget.bookingId ?? 'general'}';

  @override
  void initState() {
    super.initState();
    _openDraft();
  }

  Future<void> _openDraft() async {
    final draft = await DraftStore.load(_draftKey);
    if (draft == null || !mounted) return;
    setState(() {
      _title.text = draft['title']?.toString() ?? '';
      _description.text = draft['description']?.toString() ?? '';
      _priority = draft['priority']?.toString() ?? 'normal';
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty || _description.text.trim().isEmpty) {
      showAppSnack(context, 'Add a title and description', error: true);
      return;
    }
    await DraftStore.save(_draftKey, {
      'title': _title.text,
      'description': _description.text,
      'priority': _priority,
    });
    setState(() => _loading = true);
    try {
      await SbmsApi.createIssue({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'priority': _priority,
        if (widget.bookingId != null) 'booking_id': widget.bookingId,
      });
      await DraftStore.clear(_draftKey);
      if (!mounted) return;
      showAppSnack(context, 'Issue submitted. Support will reply in the thread.');
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      showActionError(context, error);
      showAppSnack(context, 'Your issue is saved as a draft on this device.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bookingId == null ? 'New issue' : 'Report booking'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (widget.bookingId != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.link, size: 18, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This issue is linked to your booking so support can see the full context.',
                      style: TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Title',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _description,
            maxLines: 6,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What happened?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _priority,
            decoration: const InputDecoration(
              labelText: 'Priority',
              prefixIcon: Icon(Icons.flag_outlined),
            ),
            items: const [
              DropdownMenuItem(value: 'normal', child: Text('Normal')),
              DropdownMenuItem(value: 'high', child: Text('High')),
              DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _priority = value);
            },
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Submit issue',
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 10),
          const Text(
            'Support agents reply inside the issue thread. Urgent safety issues should also use SOS inside an active booking.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
