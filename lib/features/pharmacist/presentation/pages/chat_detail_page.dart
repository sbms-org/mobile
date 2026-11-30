import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:servicebook/core/api/chat_api.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/chat_model.dart';
import 'package:servicebook/core/providers/chat_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/core/utils/logger.dart';

class ChatDetailPage extends ConsumerStatefulWidget {
  final ChatRoom? room;
  final String? otherUserId;
  final String? productId;
  final String? initialMessage;

  const ChatDetailPage({
    super.key,
    this.room,
    this.otherUserId,
    this.productId,
    this.initialMessage,
  });

  @override
  ConsumerState<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends ConsumerState<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  ChatRoom? _activeRoom;
  bool _isLoadingRoom = false;
  bool _isSending = false;
  bool _isAtBottom = true;
  bool _otherUserTyping = false;
  Timer? _typingDebounce;

  @override
  void initState() {
    super.initState();
    _activeRoom = widget.room;
    if (widget.initialMessage != null) {
      _messageController.text = widget.initialMessage!;
    }

    if (_activeRoom == null && widget.otherUserId != null) {
      _initializeRoom();
    }

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _typingDebounce?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final isAtBottom = _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 60;
    if (isAtBottom != _isAtBottom) {
      setState(() => _isAtBottom = isAtBottom);
    }
  }

  Future<void> _initializeRoom() async {
    setState(() => _isLoadingRoom = true);
    AppLogger.i('ChatDetailPage: Initializing room for user ${widget.otherUserId}');
    try {
      final chatApi = ref.read(chatApiProvider);
      final room = await chatApi.getOrCreateChat(
        widget.otherUserId!,
        productId: widget.productId,
      );
      if (mounted) {
        setState(() {
          _activeRoom = room;
          _isLoadingRoom = false;
        });
      }
    } catch (e, st) {
      AppLogger.e('ChatDetailPage: Error initializing chat: $e', e, st);
      if (mounted) {
        setState(() => _isLoadingRoom = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing chat: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final chatApi = ref.read(chatApiProvider);
    final currentUserId = chatApi.currentUserId;
    final myProfile = ref.watch(profileProvider).value;
    final bool isPharmacist = myProfile?.role == 'pharmacist' || myProfile?.role == 'seller';

    if (_isLoadingRoom) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.primary, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_activeRoom == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.primary, elevation: 0),
        body: const Center(child: Text('Failed to initialize chat.')),
      );
    }

    final chatId = _activeRoom!.id;
    final otherParticipantIds = _activeRoom!.participantIds
            ?.where((id) => id != currentUserId)
            .toList() ??
        [];
    final otherUserId =
        otherParticipantIds.isNotEmpty ? otherParticipantIds.first : '';

    // Watch realtime streams
    final messagesAsync = ref.watch(chatMessagesStreamProvider(chatId));
    final isOnline = false;

    // Watch typing indicator
    ref.listen(typingStatusProvider((chatId: chatId, otherUserId: otherUserId)),
        (previous, next) {
      final typing = next.asData?.value ?? false;
      if (typing != _otherUserTyping) {
        setState(() => _otherUserTyping = typing);
      }
    });

    // Auto-scroll on new messages
    ref.listen(chatMessagesStreamProvider(chatId), (previous, next) {
      if (next.hasValue && (previous?.value?.length ?? 0) < next.value!.length) {
        if (_isAtBottom) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        }
      }
    });

    // Mark as read on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      chatApi.markAsRead(chatId);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: _buildAppBar(context, isPharmacist, isOnline),
      body: Column(
        children: [
          if (_activeRoom!.productName != null) _buildProductBanner(),
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: Stack(
                    children: [
                      ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          final isMe = message.senderId == currentUserId;

                          bool showDate = index == 0;
                          if (index > 0) {
                            final prevDate = messages[index - 1].createdAt;
                            final currDate = message.createdAt;
                            if (prevDate != null && currDate != null) {
                              showDate = prevDate.day != currDate.day ||
                                  prevDate.month != currDate.month ||
                                  prevDate.year != currDate.year;
                            }
                          }

                          return Column(
                            children: [
                              if (showDate && message.createdAt != null)
                                _buildDateHeader(message.createdAt!),
                              _buildMessageBubble(message, isMe),
                            ],
                          );
                        },
                      ),
                      // Typing indicator
                      if (_otherUserTyping)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _buildTypingIndicator(),
                        ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) {
                AppLogger.e('ChatDetailPage: Error: $e', e, st);
                return Center(child: Text('Error: $e'));
              },
            ),
          ),
          _buildMessageInput(l10n, chatApi, otherUserId),
        ],
      ),
    );
  }

  Widget _buildProductBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              image: _activeRoom!.productPhoto != null
                  ? DecorationImage(
                      image: NetworkImage(_activeRoom!.productPhoto!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _activeRoom!.productPhoto == null
                ? const Icon(Icons.medication, size: 24, color: AppColors.primary)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inquiry about product',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _activeRoom!.productName!,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Iconsax.arrow_right_3, size: 18, color: Colors.white),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isPharmacist, bool isOnline) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, size: 24),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: _activeRoom!.otherParticipantPhoto != null
                    ? NetworkImage(_activeRoom!.otherParticipantPhoto!)
                    : null,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: _activeRoom!.otherParticipantPhoto == null
                    ? const Icon(Iconsax.user, size: 20, color: Colors.white)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isOnline ? Colors.green : Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _activeRoom!.otherParticipantName ?? 'User',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  isOnline
                      ? 'Online'
                      : (isPharmacist ? 'Customer Inquiry' : 'Pharmacist'),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Iconsax.info_circle, size: 22, color: Colors.white),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildDateHeader(DateTime date) {
    final now = DateTime.now();
    final isToday = date.day == now.day && date.month == now.month && date.year == now.year;
    final isYesterday = date.day == now.day - 1 && date.month == now.month && date.year == now.year;

    String label;
    if (isToday) {
      label = 'Today';
    } else if (isYesterday) {
      label = 'Yesterday';
    } else {
      label = DateFormat('MMMM dd, yyyy').format(date);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
              ),
            ],
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMe) {
    final isImage = message.type == 'image';
    final hasAttachment = message.attachmentUrl != null && message.attachmentUrl!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) ...[
                CircleAvatar(
                  radius: 12,
                  backgroundImage: _activeRoom!.otherParticipantPhoto != null
                      ? NetworkImage(_activeRoom!.otherParticipantPhoto!)
                      : null,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  padding: isImage
                      ? const EdgeInsets.all(4)
                      : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isMe && !isImage ? AppColors.primaryGradient : null,
                    color: isMe
                        ? (isImage ? Colors.transparent : null)
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isMe ? 18 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 18),
                    ),
                    boxShadow: isImage ? null : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isImage && hasAttachment
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: CachedNetworkImage(
                            imageUrl: message.attachmentUrl!,
                            placeholder: (context, url) => Container(
                              width: 200,
                              height: 200,
                              color: Colors.grey.shade200,
                              child: const Center(child: CircularProgressIndicator()),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Iconsax.image),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text(
                          message.content,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: isMe ? Colors.white : AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(
              top: 4,
              left: isMe ? 0 : 40,
              right: isMe ? 4 : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('hh:mm a').format(message.createdAt ?? DateTime.now()),
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Iconsax.tick_circle : Iconsax.tick_circle,
                    size: 10,
                    color: message.isRead ? AppColors.primary : Colors.grey,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      color: const Color(0xFFF8F9FE),
      child: Row(
        children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: Colors.white,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_activeRoom!.otherParticipantName ?? 'User'} is typing...',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(L10n l10n, ChatApi chatApi, String otherUserId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildInputActionButton(
              icon: Iconsax.add,
              onTap: () => _showAttachmentOptions(chatApi),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FB),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE8ECF2)),
                ),
                child: TextField(
                  controller: _messageController,
                  maxLines: 5,
                  minLines: 1,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.grey.shade500,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (_) => _onTypingChanged(chatApi, _activeRoom!.id),
                  onSubmitted: (_) => _sendMessage(chatApi),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildSendButton(chatApi),
          ],
        ),
      ),
    );
  }

  void _onTypingChanged(ChatApi chatApi, String chatId) {
    _typingDebounce?.cancel();
    chatApi.broadcastTyping(chatId, true);
    _typingDebounce = Timer(const Duration(milliseconds: 1500), () {
      chatApi.broadcastTyping(chatId, false);
    });
  }

  Widget _buildInputActionButton({required IconData icon, required VoidCallback onTap}) {
    return Container(
      height: 44,
      width: 44,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.primary, size: 22),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildSendButton(ChatApi chatApi) {
    final hasText = _messageController.text.trim().isNotEmpty;
    return Container(
      height: 44,
      width: 44,
      decoration: BoxDecoration(
        color: hasText ? AppColors.primary : AppColors.primary.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: _isSending
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : IconButton(
              icon: const Icon(Iconsax.send_1, color: Colors.white, size: 20),
              onPressed: hasText ? () => _sendMessage(chatApi) : null,
              padding: EdgeInsets.zero,
            ),
    );
  }

  void _showAttachmentOptions(ChatApi chatApi) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAttachmentOption(
                  icon: Iconsax.camera,
                  label: 'Camera',
                  color: Colors.blue,
                  onTap: () => _pickImage(ImageSource.camera, chatApi),
                ),
                _buildAttachmentOption(
                  icon: Iconsax.image,
                  label: 'Gallery',
                  color: Colors.purple,
                  onTap: () => _pickImage(ImageSource.gallery, chatApi),
                ),
                _buildAttachmentOption(
                  icon: Iconsax.document,
                  label: 'Document',
                  color: Colors.orange,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _pickImage(ImageSource source, ChatApi chatApi) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (image != null && _activeRoom != null) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator()),
        );
      }

      try {
        final url = await chatApi.uploadToCloudinary(
          image.path,
          bytes: await image.readAsBytes(),
        );

        if (url != null) {
          await chatApi.sendMessage(
            chatId: _activeRoom!.id,
            content: 'Sent an image',
            type: 'image',
            attachmentUrl: url,
          );
        }

        if (mounted) Navigator.pop(context);
        _scrollToBottom();
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error uploading image: $e')),
          );
        }
      }
    }
  }

  void _sendMessage(ChatApi chatApi) async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _activeRoom == null || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();

    // Broadcast typing stopped
    chatApi.broadcastTyping(_activeRoom!.id, false);

    final result = await chatApi.sendMessage(
      chatId: _activeRoom!.id,
      content: text,
    );

    if (mounted) {
      setState(() => _isSending = false);
      if (result['success'] == true) {
        _scrollToBottom();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] as String? ?? 'Failed to send')),
        );
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
}
