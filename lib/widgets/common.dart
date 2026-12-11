import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/formatters.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool expand;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );
    final button = FilledButton(
      onPressed: loading ? null : onPressed,
      child: child,
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.arrow_forward, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeading(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  final String? label;
  const LoadingView({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (label != null) ...[
              const SizedBox(height: 14),
              Text(label!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.textSecondary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: 200,
                child: PrimaryButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: 180,
                child: PrimaryButton(label: 'Try again', onPressed: onRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const StatusPill({super.key, required this.label, required this.color});

  factory StatusPill.booking(String? status) {
    return StatusPill(
      label: BookingStatusLabel.of(status),
      color: BookingStatusLabel.color(status),
    );
  }

  factory StatusPill.issue(String? status) {
    return StatusPill(
      label: IssueStatusLabel.of(status),
      color: IssueStatusLabel.color(status),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class BookingStatusLabel {
  static String of(String? status) {
    const map = <String, String>{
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
    return map[status] ?? _title(status);
  }

  static Color color(String? status) {
    switch (status) {
      case 'completed':
      case 'settled':
        return const Color(0xFF2E7D32);
      case 'cancelled':
      case 'declined':
      case 'expired':
      case 'no_show':
        return const Color(0xFFC62828);
      case 'confirmed':
      case 'on_the_way':
      case 'arrived':
      case 'in_progress':
        return AppColors.primary;
      case 'offered':
        return const Color(0xFFEF6C00);
      default:
        return AppColors.textSecondary;
    }
  }
}

class IssueStatusLabel {
  static String of(String? status) {
    const map = <String, String>{
      'new': 'New',
      'in_review': 'In review',
      'waiting_for_user': 'Waiting for you',
      'escalated': 'Escalated',
      'resolved': 'Resolved',
      'dismissed': 'Dismissed',
      'closed': 'Closed',
      'reopened': 'Reopened',
    };
    return map[status] ?? _title(status);
  }

  static Color color(String? status) {
    switch (status) {
      case 'resolved':
      case 'closed':
        return const Color(0xFF2E7D32);
      case 'dismissed':
        return const Color(0xFFC62828);
      case 'escalated':
        return const Color(0xFFC62828);
      case 'in_review':
      case 'waiting_for_user':
      case 'reopened':
        return const Color(0xFFEF6C00);
      default:
        return AppColors.primary;
    }
  }
}

class AvatarCircle extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;

  const AvatarCircle({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.secondary,
      backgroundImage:
          imageUrl != null && imageUrl!.isNotEmpty ? NetworkImage(imageUrl!) : null,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? null
          : Text(
              initialsOf(name),
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.34,
              ),
            ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          if (trailing != null) trailing! else Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showAppSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.error : AppColors.textPrimary,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// A text-input dialog that owns its [TextEditingController].
///
/// A caller must not create the controller and dispose it as soon as
/// `showDialog` returns. The dialog route is still running its exit animation
/// and rebuilds the [TextField], which then fails with
/// "A TextEditingController was used after being disposed" and cascades into
/// layout/assertion errors. Owning the controller here disposes it only once
/// the dialog is really gone.
class TextPromptDialog extends StatefulWidget {
  final String title;
  final String? hint;
  final String? label;
  final String? suffix;
  final String confirmLabel;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextAlign textAlign;
  final TextStyle? style;
  final bool autofocus;
  final Widget Function(BuildContext context, TextEditingController controller)?
      extraActionBuilder;

  const TextPromptDialog({
    super.key,
    required this.title,
    this.hint,
    this.label,
    this.suffix,
    this.confirmLabel = 'Confirm',
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textAlign = TextAlign.start,
    this.style,
    this.autofocus = true,
    this.extraActionBuilder,
  });

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      textAlign: widget.textAlign,
      style: widget.style,
      decoration: InputDecoration(
        hintText: widget.hint,
        labelText: widget.label,
        suffixText: widget.suffix,
        alignLabelWithHint: widget.maxLines > 1,
        counterText: widget.maxLength == null ? null : '',
      ),
    );
    final extra = widget.extraActionBuilder;
    return AlertDialog(
      title: Text(widget.title),
      content: extra == null
          ? field
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [field, extra(context, _controller)],
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// A horizontal, read-only strip of work-post media.
///
/// Images render from their absolute storage URL; videos get a play badge
/// because their poster frame is not part of the API payload.
class MediaStrip extends StatelessWidget {
  final List<dynamic> media;
  final double height;

  const MediaStrip({super.key, required this.media, this.height = 120});

  @override
  Widget build(BuildContext context) {
    final items = media.whereType<Map>().toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(items[index]);
          final url = item['url']?.toString() ?? '';
          final isVideo = item['media_type'] == 'video';
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: height,
              child: isVideo
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          color: AppColors.textSecondary.withValues(alpha: 0.15),
                        ),
                        const Center(
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.play_arrow,
                                color: Colors.white, size: 22),
                          ),
                        ),
                      ],
                    )
                  : url.isEmpty
                      ? const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.textSecondary,
                          ),
                        )
                      : Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
            ),
          );
        },
      ),
    );
  }
}

/// A compact, read-only 1–5 star rating.
class StarRow extends StatelessWidget {
  final int rating;
  final double size;

  const StarRow({super.key, required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) {
    final value = rating.clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 1; index <= 5; index++)
          Icon(
            index <= value ? Icons.star_rounded : Icons.star_border_rounded,
            size: size,
            color: index <= value
                ? const Color(0xFFF5A623)
                : AppColors.textSecondary,
          ),
      ],
    );
  }
}

String _title(String? value) {
  if (value == null || value.isEmpty) return 'Unknown';
  return value
      .split('_')
      .map((part) =>
          part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}
