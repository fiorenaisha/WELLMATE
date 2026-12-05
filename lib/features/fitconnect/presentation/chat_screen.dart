import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/social_store.dart';

/// Room chat: teman (FCN-07/08) dan komunitas (FCN-06).
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.thread});

  final ChatThread thread;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom(animate: false));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom({bool animate = true}) {
    if (!_scroll.hasClients) return;
    final target = _scroll.position.maxScrollExtent;
    if (animate) {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      _scroll.jumpTo(target);
    }
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    AppScope.of(context).social.sendMessage(widget.thread, text: text);
    _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
      if (file == null || !mounted) return;
      AppScope.of(context).social.sendMessage(widget.thread, imagePath: file.path);
      WidgetsBinding.instance.addPostFrameCallback((_) => _toBottom());
    } catch (_) {
      if (mounted) showWmSnack(context, 'Tidak bisa membuka ${source == ImageSource.camera ? 'kamera' : 'galeri'}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    final t = widget.thread;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: _ChatBackdrop()),
          Column(
            children: [
              _ChatHeader(thread: t),
              Expanded(
                child: ListenableBuilder(
                  listenable: social,
                  builder: (context, _) => ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    itemCount: t.messages.length + (t.isCommunity ? 0 : 1),
                    itemBuilder: (context, i) {
                      if (!t.isCommunity && i == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Center(
                            child: Text(
                              'TODAY',
                              style: AppText.m(10, weight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1),
                            ),
                          ),
                        );
                      }
                      final m = t.messages[t.isCommunity ? i : i - 1];
                      return t.isCommunity ? _CommunityBubble(message: m) : _FriendBubble(message: m);
                    },
                  ),
                ),
              ),
              t.isCommunity ? _communityInput() : _friendInput(),
            ],
          ),
        ],
      ),
    );
  }

  /// Input chat teman (FCN-08): +, field, mikrofon, kamera.
  Widget _friendInput() {
    return Container(
      color: const Color(0xFF111111),
      padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + MediaQuery.of(context).padding.bottom),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kirim foto',
            onPressed: () => _pickImage(ImageSource.gallery),
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
          Expanded(
            child: TextField(
              controller: _input,
              style: AppText.i(14),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: 'Write a message...',
                hintStyle: AppText.i(13, color: AppColors.textMuted),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _input,
            builder: (context, value, _) => value.text.trim().isEmpty
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Pesan suara',
                        onPressed: () => showWmSnack(context, 'Pesan suara belum tersedia di versi ini.'),
                        icon: const Icon(Icons.mic_none_rounded, color: Colors.white),
                      ),
                      IconButton(
                        tooltip: 'Kamera',
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined, color: Colors.white),
                      ),
                    ],
                  )
                : IconButton(
                    tooltip: 'Kirim',
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded, color: AppColors.button),
                  ),
          ),
        ],
      ),
    );
  }

  /// Input chat komunitas (FCN-06): kapsul kuning "Share your progress...".
  Widget _communityInput() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 12 + MediaQuery.of(context).padding.bottom),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.button,
          borderRadius: BorderRadius.circular(25),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Kirim foto',
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.black87),
            ),
            Expanded(
              child: TextField(
                controller: _input,
                style: AppText.i(14, color: Colors.black),
                cursorColor: Colors.black,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Share your progress...',
                  hintStyle: AppText.i(13, color: Colors.black54),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Kirim',
              onPressed: _send,
              icon: const Icon(Icons.send_rounded, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.thread});

  final ChatThread thread;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, MediaQuery.of(context).padding.top + 8, 16, 12),
      color: const Color(0xE6111111),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kembali',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          Avatar(image: thread.avatar, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Text(thread.title, style: AppText.m(15, weight: FontWeight.w700)),
          ),
          Material(
            color: const Color(0xFF2A2A2A),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Telepon',
              onPressed: () => showWmSnack(context, 'Panggilan belum tersedia di versi ini.'),
              icon: const Icon(Icons.call_outlined, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

/// Latar kuning-hitam bergelombang di belakang chat.
class _ChatBackdrop extends StatelessWidget {
  const _ChatBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-1.1, -0.6),
          radius: 1.1,
          colors: [Color(0xFFB88A00), Color(0xFF3A2D00), Colors.black],
          stops: [0, 0.45, 1],
        ),
      ),
    );
  }
}

class _FriendBubble extends StatelessWidget {
  const _FriendBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final me = message.fromMe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: me ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.66),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: me ? AppColors.button : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(me ? 14 : 4),
                  bottomRight: Radius.circular(me ? 4 : 14),
                ),
              ),
              child: _MessageContent(message: message, dark: me),
            ),
          ),
          const SizedBox(height: 4),
          Text(clockAmPm(message.time), style: AppText.i(9, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _CommunityBubble extends StatelessWidget {
  const _CommunityBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final me = message.fromMe;
    final maxW = MediaQuery.of(context).size.width * 0.66;
    if (me) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.button,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _MessageContent(message: message, dark: true),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('DELIVERED', style: AppText.i(8, color: AppColors.textMuted, letterSpacing: 0.6)),
                const SizedBox(width: 4),
                const Icon(Icons.check_circle_rounded, size: 10, color: AppColors.button),
              ],
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Avatar(image: message.senderAvatar, size: 30),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.sender != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(message.sender!, style: AppText.i(12, color: AppColors.textSecondary)),
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxW),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F1F1F),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2C2C2E)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MessageContent(message: message, dark: false),
                        if (message.activityTitle != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF151515),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF2C2C2E)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.button,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.directions_run_rounded, color: Colors.black),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        message.activityTitle!,
                                        style: AppText.i(14, weight: FontWeight.w700, color: AppColors.button),
                                      ),
                                      Text(
                                        message.activitySubtitle ?? '',
                                        style: AppText.i(13, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(clockAmPm(message.time), style: AppText.i(9, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageContent extends StatelessWidget {
  const _MessageContent({required this.message, required this.dark});

  final ChatMessage message;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final textColor = dark ? Colors.black : Colors.white;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.imagePath != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: WmImage(message.imagePath!, isFile: true, fit: BoxFit.cover),
          ),
        if (message.imagePath != null && message.text.isNotEmpty) const SizedBox(height: 8),
        if (message.text.isNotEmpty)
          Text(
            message.text,
            style: AppText.i(14, weight: dark ? FontWeight.w600 : FontWeight.w400, color: textColor, height: 1.35),
          ),
      ],
    );
  }
}
