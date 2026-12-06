import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class WorkPostsPage extends StatefulWidget {
  const WorkPostsPage({super.key});

  @override
  State<WorkPostsPage> createState() => _WorkPostsPageState();
}

class _WorkPostsPageState extends State<WorkPostsPage> {
  List<Map<String, dynamic>> _posts = const [];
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
      final posts = await SbmsApi.myWorkPosts();
      if (!mounted) return;
      setState(() => _posts = posts);
    } catch (error) {
      if (mounted) setState(() => _error = describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _publish(String id) async {
    try {
      await SbmsApi.publishWorkPost(id);
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: const Text('Work posts'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateWorkPostPage()),
          );
          _load();
        },
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('New post'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const LoadingView()
            : _error != null
                ? ErrorView(message: _error!, onRetry: _load)
                : _posts.isEmpty
                    ? const EmptyState(
                        icon: Icons.photo_library_outlined,
                        title: 'No work posts yet',
                        message:
                            'Share finished jobs to build trust. Posts backed by a completed booking show a verified badge.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                        itemCount: _posts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final post = _posts[index];
                          final status = post['status']?.toString() ?? 'draft';
                          return AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    StatusPill(
                                      label: status == 'published'
                                          ? (post['type'] == 'verified_job'
                                              ? 'Verified job'
                                              : 'Published')
                                          : 'Draft',
                                      color: status == 'published'
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                    const Spacer(),
                                    Text(
                                      relativeLabel(post['created_at']),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (post['title_en'] != null &&
                                    post['title_en'].toString().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      post['title_en'].toString(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                Text(
                                  post['caption']?.toString() ??
                                      post['description_en']?.toString() ??
                                      'No caption',
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.favorite_border,
                                        size: 15,
                                        color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${(post['counts'] is Map ? (post['counts'] as Map)['likes'] : 0) ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    const Icon(Icons.visibility_outlined,
                                        size: 15,
                                        color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${(post['counts'] is Map ? (post['counts'] as Map)['views'] : 0) ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (status != 'published')
                                      TextButton(
                                        onPressed: () =>
                                            _publish(post['id'].toString()),
                                        child: const Text('Publish'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}

class CreateWorkPostPage extends StatefulWidget {
  const CreateWorkPostPage({super.key});

  @override
  State<CreateWorkPostPage> createState() => _CreateWorkPostPageState();
}

class _CreateWorkPostPageState extends State<CreateWorkPostPage> {
  final _title = TextEditingController();
  final _caption = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _title.dispose();
    _caption.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_caption.text.trim().isEmpty) {
      showAppSnack(context, 'Write a caption', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await SbmsApi.createWorkPost({
        if (_title.text.trim().isNotEmpty) 'title_en': _title.text.trim(),
        'caption': _caption.text.trim(),
        'status': 'published',
      });
      if (!mounted) return;
      showAppSnack(context, 'Work post published');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New work post'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const AppCard(
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Posts are public. To publish a verified job with media, start from a completed booking and confirm the client consent.',
                    style: TextStyle(fontSize: 12.5, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Title (optional)',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _caption,
            maxLines: 6,
            maxLength: 5000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What did you work on?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Publish post',
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
