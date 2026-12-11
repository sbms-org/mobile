import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../widgets/common.dart';

const int _maxMedia = 10;
const int _maxVideos = 3;

bool _isVideoMime(String mime) => mime.startsWith('video/');

String _mimeTypeFor(String filename) {
  final ext = filename.split('.').last.toLowerCase();
  switch (ext) {
    case 'png':
      return 'image/png';
    case 'webp':
      return 'image/webp';
    case 'gif':
      return 'image/gif';
    case 'mp4':
      return 'video/mp4';
    case 'webm':
      return 'video/webm';
    case 'mov':
      return 'video/quicktime';
    case 'pdf':
      return 'application/pdf';
    default:
      return 'image/jpeg';
  }
}

class _PendingMedia {
  final String name;
  final String mimeType;
  final Uint8List bytes;

  const _PendingMedia({
    required this.name,
    required this.mimeType,
    required this.bytes,
  });

  bool get isVideo => _isVideoMime(mimeType);
}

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

  Future<void> _openEditor([Map<String, dynamic>? post]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WorkPostEditorPage(post: post)),
    );
    if (changed == true) await _load();
  }

  Future<void> _act(String id, String action) async {
    try {
      switch (action) {
        case 'publish':
          await SbmsApi.publishWorkPost(id);
        case 'hide':
          await SbmsApi.hideWorkPost(id);
        case 'unhide':
          await SbmsApi.unhideWorkPost(id);
      }
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  Future<void> _delete(Map<String, dynamic> post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete work post?'),
        content: const Text(
          'The post and its media will be removed permanently. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await SbmsApi.deleteWorkPost(post['id'].toString());
      await _load();
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work posts'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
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
                  return _WorkPostCard(
                    post: post,
                    onEdit: () => _openEditor(post),
                    onDelete: () => _delete(post),
                    onAct: (action) => _act(post['id'].toString(), action),
                  );
                },
              ),
      ),
    );
  }
}

class _WorkPostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onAct;

  const _WorkPostCard({
    required this.post,
    required this.onEdit,
    required this.onDelete,
    required this.onAct,
  });

  @override
  Widget build(BuildContext context) {
    final status = post['status']?.toString() ?? 'draft';
    final media = post['media'] is List
        ? (post['media'] as List).whereType<Map>().toList()
        : const <Map>[];
    final counts = post['counts'] is Map
        ? Map<String, dynamic>.from(post['counts'] as Map)
        : const <String, dynamic>{};
    final title = post['title_en']?.toString();
    final caption =
        post['caption']?.toString() ??
        post['description_en']?.toString() ??
        'No caption';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: _statusLabel(status, post['type']?.toString()),
                color: _statusColor(status),
              ),
              const Spacer(),
              Text(
                relativeLabel(post['created_at']),
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Post actions',
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                  if (value == 'publish' ||
                      value == 'hide' ||
                      value == 'unhide') {
                    onAct(value);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  if (status == 'published')
                    const PopupMenuItem(value: 'hide', child: Text('Hide'))
                  else if (status == 'hidden')
                    const PopupMenuItem(value: 'unhide', child: Text('Unhide'))
                  else
                    const PopupMenuItem(
                      value: 'publish',
                      child: Text('Publish'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (media.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: media.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) =>
                    _MediaThumb(media: Map<String, dynamic>.from(media[index])),
              ),
            ),
          ],
          if (title != null && title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            caption,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13.5, height: 1.45),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.favorite_border,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${counts['likes'] ?? 0}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 14),
              const Icon(
                Icons.visibility_outlined,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${counts['views'] ?? 0}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              if (status == 'published')
                TextButton(
                  onPressed: () => onAct('hide'),
                  child: const Text('Hide'),
                )
              else if (status == 'hidden')
                TextButton(
                  onPressed: () => onAct('unhide'),
                  child: const Text('Unhide'),
                )
              else
                TextButton(
                  onPressed: () => onAct('publish'),
                  child: const Text('Publish'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MediaThumb extends StatelessWidget {
  final Map<String, dynamic> media;
  final VoidCallback? onRemove;
  final bool pending;

  const _MediaThumb({required this.media, this.onRemove, this.pending = false});

  @override
  Widget build(BuildContext context) {
    final url = media['url']?.toString();
    final isVideo = media['media_type'] == 'video';
    final bytes = media['_bytes'];

    Widget preview;
    if (bytes is Uint8List) {
      preview = Image.memory(bytes, fit: BoxFit.cover);
    } else if (url != null && url.isNotEmpty) {
      preview = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: AppColors.textSecondary,
          ),
        ),
      );
    } else {
      preview = const Center(
        child: Icon(Icons.image_outlined, color: AppColors.textSecondary),
      );
    }

    return SizedBox(
      width: 96,
      height: 96,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: AppColors.cardBorder.withValues(alpha: 0.25)),
            preview,
            if (isVideo)
              const Center(
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.play_arrow, color: Colors.white, size: 22),
                ),
              ),
            if (pending)
              const Positioned(
                left: 6,
                bottom: 6,
                child: StatusPill(label: 'New', color: AppColors.primary),
              ),
            if (onRemove != null)
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: onRemove,
                  child: const CircleAvatar(
                    radius: 11,
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WorkPostEditorPage extends StatefulWidget {
  final Map<String, dynamic>? post;

  const WorkPostEditorPage({super.key, this.post});

  @override
  State<WorkPostEditorPage> createState() => _WorkPostEditorPageState();
}

class _WorkPostEditorPageState extends State<WorkPostEditorPage> {
  final _picker = ImagePicker();
  late final TextEditingController _title;
  late final TextEditingController _caption;
  late List<Map<String, dynamic>> _existingMedia;
  final List<_PendingMedia> _pending = [];
  bool _isRemote = false;
  bool _publishNow = false;
  bool _saving = false;
  String? _progress;

  /// The post being edited, or the draft created on a previous save attempt.
  /// Keeping it means a failed upload can be retried without creating a
  /// second draft.
  String? _postId;

  bool get _isEditing => _postId != null;

  @override
  void initState() {
    super.initState();
    final post = widget.post;
    _title = TextEditingController(text: post?['title_en']?.toString() ?? '');
    _caption = TextEditingController(text: post?['caption']?.toString() ?? '');
    _isRemote = post?['is_remote'] == true;
    _postId = post?['id']?.toString();
    _existingMedia = post?['media'] is List
        ? (post!['media'] as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
        : [];
    // Editing keeps the current visibility; a new post defaults to publishing.
    _publishNow = !_isEditing && post?['status'] == null;
  }

  @override
  void dispose() {
    _title.dispose();
    _caption.dispose();
    super.dispose();
  }

  int get _videoCount =>
      _existingMedia.where((media) => media['media_type'] == 'video').length +
      _pending.where((media) => media.isVideo).length;

  int get _mediaCount => _existingMedia.length + _pending.length;

  Future<void> _pickImages() async {
    try {
      final files = await _picker.pickMultiImage();
      await _addPicked(files);
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file != null) await _addPicked([file]);
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  Future<void> _addPicked(List<XFile> files) async {
    if (files.isEmpty) return;
    final additions = <_PendingMedia>[];
    for (final file in files) {
      final mime = (file.mimeType?.isNotEmpty ?? false)
          ? file.mimeType!
          : _mimeTypeFor(file.name);
      additions.add(
        _PendingMedia(
          name: file.name.isEmpty ? 'work-post-media' : file.name,
          mimeType: mime,
          bytes: await file.readAsBytes(),
        ),
      );
    }
    if (!mounted) return;
    final total = _mediaCount + additions.length;
    final videos =
        _videoCount + additions.where((media) => media.isVideo).length;
    if (total > _maxMedia) {
      showAppSnack(
        context,
        'A post can hold at most $_maxMedia media items.',
        error: true,
      );
      return;
    }
    if (videos > _maxVideos) {
      showAppSnack(
        context,
        'A post can hold at most $_maxVideos videos.',
        error: true,
      );
      return;
    }
    setState(() => _pending.addAll(additions));
  }

  Future<void> _removeExisting(Map<String, dynamic> media) async {
    final postId = _postId;
    final mediaId = media['id']?.toString();
    if (postId == null || mediaId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove media?'),
        content: const Text(
          'The file is detached from this post immediately. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _saving = true);
    try {
      await SbmsApi.removeWorkPostMedia(postId, mediaId);
      if (mounted) {
        setState(() => _existingMedia.remove(media));
        showAppSnack(context, 'Media removed');
      }
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final caption = _caption.text.trim();
    if (title.isEmpty && caption.isEmpty && _mediaCount == 0) {
      showAppSnack(
        context,
        'Add a title, a caption or at least one photo.',
        error: true,
      );
      return;
    }
    if (_mediaCount > _maxMedia || _videoCount > _maxVideos) {
      showAppSnack(
        context,
        'Media limits: $_maxMedia items and $_maxVideos videos per post.',
        error: true,
      );
      return;
    }

    setState(() {
      _saving = true;
      _progress = null;
    });
    final wasEditing = _isEditing;
    try {
      final String postId;
      if (wasEditing) {
        postId = _postId!;
        await SbmsApi.updateWorkPost(postId, {
          'title_en': title,
          'caption': caption,
          'is_remote': _isRemote,
        });
      } else {
        final created = await SbmsApi.createWorkPost({
          if (title.isNotEmpty) 'title_en': title,
          if (caption.isNotEmpty) 'caption': caption,
          'is_remote': _isRemote,
          'status': 'draft',
        });
        postId = created['id']?.toString() ?? '';
        if (postId.isEmpty) {
          throw Exception('The post could not be created.');
        }
        _postId = postId;
      }

      if (_pending.isNotEmpty) {
        final items = <Map<String, dynamic>>[];
        for (var index = 0; index < _pending.length; index++) {
          final media = _pending[index];
          setState(
            () => _progress = 'Uploading ${index + 1} of ${_pending.length}…',
          );
          final url = await SbmsApi.uploadWorkPostMedia(
            bytes: media.bytes,
            filename: media.name,
            mimeType: media.mimeType,
          );
          items.add({
            'url': url,
            'media_type': media.isVideo ? 'video' : 'image',
          });
        }
        setState(() => _progress = 'Attaching media…');
        await SbmsApi.addWorkPostMedia(postId, items);
      }

      if (_publishNow) {
        setState(() => _progress = 'Publishing…');
        try {
          await SbmsApi.publishWorkPost(postId);
        } catch (error) {
          // The post is saved; a verified job may still need client consent.
          if (mounted) showActionError(context, error);
        }
      }

      if (!mounted) return;
      showAppSnack(
        context,
        wasEditing ? 'Work post updated' : 'Work post created',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit work post' : 'New work post'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          AppCard(
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isEditing
                        ? 'Editing a verified job after consent requires a new consent request. Changing media always does.'
                        : 'Posts are public. Add up to $_maxMedia photos or $_maxVideos videos (60 seconds each). A verified job needs the client\'s consent before it can be published.',
                    style: const TextStyle(fontSize: 12.5, height: 1.45),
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Remote work'),
            subtitle: const Text(
              'The job did not happen at the client\'s address',
            ),
            value: _isRemote,
            onChanged: _saving
                ? null
                : (value) => setState(() => _isRemote = value),
          ),
          const SizedBox(height: 8),
          SectionHeading('Media ($_mediaCount/$_maxMedia)'),
          const SizedBox(height: 8),
          if (_mediaCount == 0)
            const Text(
              'No media yet. Add photos or a short video.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final media in _existingMedia)
                  _MediaThumb(
                    media: media,
                    onRemove: _saving ? null : () => _removeExisting(media),
                  ),
                for (var index = 0; index < _pending.length; index++)
                  _MediaThumb(
                    pending: true,
                    media: {
                      'media_type': _pending[index].isVideo ? 'video' : 'image',
                      '_bytes': _pending[index].bytes,
                    },
                    onRemove: _saving
                        ? null
                        : () => setState(() => _pending.removeAt(index)),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _saving || _mediaCount >= _maxMedia
                    ? null
                    : _pickImages,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Add photos'),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _saving || _mediaCount >= _maxMedia
                    ? null
                    : _pickVideo,
                icon: const Icon(Icons.videocam_outlined),
                label: const Text('Add video'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_isEditing ? 'Publish after saving' : 'Publish now'),
            subtitle: Text(
              _isEditing
                  ? 'Re-publish this post when you are done.'
                  : 'Verified jobs stay unpublished until the client consents.',
            ),
            value: _publishNow,
            onChanged: _saving
                ? null
                : (value) => setState(() => _publishNow = value),
          ),
          if (_progress != null) ...[
            const SizedBox(height: 8),
            Text(
              _progress!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          PrimaryButton(
            label: _isEditing ? 'Save changes' : 'Create post',
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

String _statusLabel(String status, String? type) {
  switch (status) {
    case 'published':
      return type == 'verified_job' ? 'Verified job' : 'Published';
    case 'hidden':
      return 'Hidden';
    case 'consent_pending':
    case 'consent_requested':
      return 'Consent needed';
    case 'consent_declined':
      return 'Consent declined';
    case 'consent_revoked':
      return 'Consent revoked';
    case 'checking':
      return 'Under review';
    case 'flagged':
      return 'Flagged';
    case 'removed':
      return 'Removed';
    default:
      return 'Draft';
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'published':
      return AppColors.success;
    case 'hidden':
    case 'consent_pending':
    case 'consent_requested':
    case 'checking':
      return AppColors.warning;
    case 'consent_declined':
    case 'consent_revoked':
    case 'flagged':
    case 'removed':
      return AppColors.error;
    default:
      return AppColors.textSecondary;
  }
}
