import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/social_store.dart';
import 'social_screens.dart';

/// Segment control "For Your Page / Community / Friends" (Navbar fitconnect).
class SegmentTabs extends StatelessWidget {
  const SegmentTabs({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const List<String> labels = ['For Your Page', 'Community', 'Friends'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 39,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? AppColors.button : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      labels[i],
                      style: AppText.m(
                        9,
                        weight: FontWeight.w700,
                        color: i == index ? Colors.black : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kartu post FYP (FCN-01): avatar, nama, waktu, Follow, teks, foto, like.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, this.highlight = false});

  final Post post;

  /// "You just posted" (FCN-03).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    final author = social.user(post.authorId);
    final isMe = post.authorId == SocialStore.meId;
    final me = AppScope.of(context).auth.currentUser;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!highlight)
                GestureDetector(
                  onTap: isMe ? null : () => openUserProfile(context, author),
                  child: Avatar(
                    image: isMe ? me?.avatarPath : author.avatar,
                    isFile: isMe && me?.avatarPath != null,
                    size: 40,
                  ),
                ),
              if (!highlight) const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: isMe ? null : () => openUserProfile(context, author),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        highlight ? 'You just posted' : author.name,
                        style: AppText.m(highlight ? 13 : 14, weight: FontWeight.w700),
                      ),
                      Text(timeAgo(post.createdAt), style: AppText.m(9, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),
              if (!isMe)
                PillButton(
                  label: social.isFollowing(author.id) ? 'Followed' : 'Follow',
                  filled: !social.isFollowing(author.id),
                  height: 26,
                  fontSize: 9,
                  onPressed: () => social.toggleFollow(author.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.text, style: AppText.m(11, color: AppColors.textSecondary)),
          if (post.location != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 12, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(post.location!, style: AppText.m(9, color: AppColors.textMuted)),
              ],
            ),
          ],
          if (post.image != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 312 / 192,
                child: WmImage(post.image!, isFile: post.imageIsFile),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Semantics(
                button: true,
                toggled: post.likedByMe,
                label: 'Suka',
                child: GestureDetector(
                  onTap: () => social.toggleLike(post),
                  child: Icon(
                    post.likedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: post.likedByMe ? const Color(0xFFFF3B30) : Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('${post.likes}', style: AppText.m(10, weight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartu komunitas rekomendasi (Bapak-bapak Sehat Keputih · 57 · Bergabung).
class CommunityCard extends StatelessWidget {
  const CommunityCard({super.key, required this.community, this.wide = false});

  final Community community;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CommunityProfileScreen(community: community)),
      ),
      child: Container(
        width: wide ? double.infinity : 280,
        height: 121,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.olive,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 94,
              height: 121,
              child: ColoredBox(
                color: Colors.black,
                child: Image.asset(community.logo, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    community.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.m(11, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.people_outline_rounded, size: 18, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text('${community.members}', style: AppText.m(9, color: Colors.white70)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 124,
                    height: 22,
                    child: Material(
                      color: community.joined ? Colors.black : AppColors.button,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => social.toggleJoin(community),
                        child: Center(
                          child: Text(
                            community.joined ? 'Bergabung ✓' : 'Bergabung',
                            style: AppText.m(
                              9,
                              weight: FontWeight.w700,
                              color: community.joined ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}

/// Baris "Recommended ... see all".
class RecommendedHeader extends StatelessWidget {
  const RecommendedHeader({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Recommended', style: AppText.m(14, weight: FontWeight.w700)),
        const Spacer(),
        TextButton(
          onPressed: onSeeAll,
          child: Text('see all', style: AppText.m(11, color: AppColors.button)),
        ),
      ],
    );
  }
}

/// Baris percakapan (Friends tab & daftar chat komunitas).
class ChatListTile extends StatelessWidget {
  const ChatListTile({super.key, required this.thread, required this.onTap});

  final ChatThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final time = thread.lastTime;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(top: 14, bottom: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFF3A3A3C))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Avatar(image: thread.avatar, size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        thread.title,
                        style: AppText.m(
                          15,
                          weight: FontWeight.w700,
                          color: thread.unread ? Colors.white : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        thread.preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.m(
                          10,
                          color: thread.unread ? AppColors.textSecondary : AppColors.textMuted,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(time == null ? '' : clock(time), style: AppText.m(9, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

void openUserProfile(BuildContext context, SocialUser user) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => UserProfileScreen(user: user)),
  );
}
