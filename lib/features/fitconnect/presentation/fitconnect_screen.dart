import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/social_store.dart';
import 'chat_screen.dart';
import 'create_post_screen.dart';
import 'fitconnect_widgets.dart';
import 'social_screens.dart';

/// FitConnect (FCN-01 s.d. FCN-05): For Your Page, Community, Friends.
/// Tombol "+" kuning di navbar membuka Create post sesuai tab aktif.
class FitConnectScreen extends StatefulWidget {
  const FitConnectScreen({super.key});

  @override
  State<FitConnectScreen> createState() => FitConnectScreenState();
}

class FitConnectScreenState extends State<FitConnectScreen> {
  int _tab = 0;
  final ScrollController _feedScroll = ScrollController();

  @override
  void dispose() {
    _feedScroll.dispose();
    super.dispose();
  }

  /// Dipanggil dari tombol "+" di navbar.
  Future<void> openCreatePost() async {
    final target = const ['fyp', 'community', 'friend'][_tab];
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => CreatePostScreen(target: target)),
    );
    if (created == true && mounted && _tab == 0 && _feedScroll.hasClients) {
      _feedScroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    return WmScaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(31, 24, 31, 8),
              child: SegmentTabs(index: _tab, onChanged: (i) => setState(() => _tab = i)),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: social,
                builder: (context, _) {
                  switch (_tab) {
                    case 1:
                      return _CommunityTab(social: social);
                    case 2:
                      return _FriendsTab(social: social);
                    default:
                      return _FeedTab(social: social, controller: _feedScroll);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedTab extends StatelessWidget {
  const _FeedTab({required this.social, required this.controller});

  final SocialStore social;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final posts = social.posts;
    final items = <Widget>[];
    if (social.uploading) {
      items.add(Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            Text('Posting...', style: AppText.m(11, color: AppColors.textMuted)),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: social.uploadProgress,
                  minHeight: 4,
                  color: AppColors.button,
                  backgroundColor: const Color(0xFF2C2C2E),
                ),
              ),
            ),
          ],
        ),
      ));
    }
    for (var i = 0; i < posts.length; i++) {
      final p = posts[i];
      if (i > 0) items.add(const Divider(color: Color(0xFF3A3A3C), height: 1));
      items.add(PostCard(post: p, highlight: p.id == social.justPostedId));
      // Rekomendasi komunitas setelah post ke-2, rekomendasi teman setelah post ke-4.
      if (i == 1) {
        items.add(const Divider(color: Color(0xFF3A3A3C), height: 1));
        items.add(const SizedBox(height: 12));
        items.add(RecommendedHeader(
          onSeeAll: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CommunitiesScreen()),
          ),
        ));
        items.add(SizedBox(
          height: 121,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 2,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, j) => CommunityCard(community: social.communities[j]),
          ),
        ));
        items.add(const SizedBox(height: 12));
      }
      if (i == 3) {
        items.add(const Divider(color: Color(0xFF3A3A3C), height: 1));
        items.add(const SizedBox(height: 12));
        items.add(RecommendedHeader(
          onSeeAll: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PeopleScreen()),
          ),
        ));
        final people = social.people.take(4).toList();
        items.add(SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: people.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, j) => _PersonCard(user: people[j]),
          ),
        ));
        items.add(const SizedBox(height: 12));
      }
    }
    if (posts.isEmpty) {
      items.add(const Padding(
        padding: EdgeInsets.only(top: 40),
        child: MessageBox(message: 'Belum ada post. Ketuk + untuk membagikan progresmu!'),
      ));
    }
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(36, 0, 36, 130),
      children: items,
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.user});

  final SocialUser user;

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    final following = social.isFollowing(user.id);
    return GestureDetector(
      onTap: () => openUserProfile(context, user),
      child: Container(
        width: 110,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.olive,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Avatar(image: user.avatar, size: 40),
            const SizedBox(height: 6),
            Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.m(10, weight: FontWeight.w700),
            ),
            const Spacer(),
            PillButton(
              label: following ? 'Followed' : 'Follow',
              filled: !following,
              height: 22,
              fontSize: 9,
              onPressed: () => social.toggleFollow(user.id),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityTab extends StatelessWidget {
  const _CommunityTab({required this.social});

  final SocialStore social;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 130),
      children: [
        SizedBox(
          height: 300,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 31),
            scrollDirection: Axis.horizontal,
            itemCount: social.communityPosts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) => _CommunityPostCard(post: social.communityPosts[i]),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Column(
            children: [
              for (final t in social.communityChats)
                ChatListTile(
                  thread: t,
                  onTap: () {
                    social.markRead(t);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ChatScreen(thread: t)),
                    );
                  },
                ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const CommunitiesScreen()),
                  ),
                  child: Text('see all community', style: AppText.m(11, color: AppColors.button)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommunityPostCard extends StatefulWidget {
  const _CommunityPostCard({required this.post});

  final CommunityPost post;

  @override
  State<_CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<_CommunityPostCard> {
  final TextEditingController _reply = TextEditingController();

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _send() {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    AppScope.of(context).social.replyCommunityPost(widget.post, text);
    _reply.clear();
    FocusScope.of(context).unfocus();
    showWmSnack(context, 'Balasan terkirim ke ${widget.post.communityName}.');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final isFile = !p.image.startsWith('assets/');
    return Container(
      width: 248,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Avatar(size: 38),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.communityName, style: AppText.m(10, weight: FontWeight.w700)),
                    Text(timeAgo(p.createdAt), style: AppText.m(8, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(height: 112, width: double.infinity, child: WmImage(p.image, isFile: isFile)),
          ),
          const SizedBox(height: 10),
          Text(p.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.m(10)),
          if (p.replies.isNotEmpty)
            Text(
              '${p.replies.length} balasan',
              style: AppText.m(8, color: AppColors.textMuted),
            ),
          const Spacer(),
          SizedBox(
            height: 30,
            child: TextField(
              controller: _reply,
              style: AppText.m(9),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: 'kirim balasan Anda',
                hintStyle: AppText.m(9, color: AppColors.textMuted),
                filled: false,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF8E8E93)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF8E8E93)),
                ),
                suffixIcon: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 14,
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded, color: AppColors.button),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendsTab extends StatelessWidget {
  const _FriendsTab({required this.social});

  final SocialStore social;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(41, 12, 41, 130),
      children: [
        for (final t in social.friendChats)
          ChatListTile(
            thread: t,
            onTap: () {
              social.markRead(t);
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => ChatScreen(thread: t)),
              );
            },
          ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PeopleScreen()),
            ),
            child: Text('see all friends', style: AppText.m(11, color: AppColors.button)),
          ),
        ),
      ],
    );
  }
}
