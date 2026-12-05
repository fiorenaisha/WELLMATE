import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/social_store.dart';
import 'chat_screen.dart';
import 'fitconnect_widgets.dart';

/// FCN-13 "People" dengan pencarian.
class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    final people = social.people
        .where((u) => u.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return WmScaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'People'),
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 8, 40, 14),
              child: SizedBox(
                height: 30,
                child: TextField(
                  style: AppText.m(11),
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: AppText.m(9, color: AppColors.textMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    filled: true,
                    fillColor: const Color(0xFF2A2A2A),
                    suffixIcon: const Icon(Icons.search_rounded, size: 16, color: AppColors.textMuted),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: people.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: MessageBox(message: 'Tidak ada pengguna dengan nama "$_query".'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(40, 0, 40, 30),
                      itemCount: people.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final u = people[i];
                        return Material(
                          color: AppColors.olive,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => openUserProfile(context, u),
                            child: SizedBox(
                              height: 64,
                              child: Row(
                                children: [
                                  const SizedBox(width: 16),
                                  Avatar(image: u.avatar, size: 40),
                                  const SizedBox(width: 16),
                                  Expanded(child: Text(u.name, style: AppText.m(13, weight: FontWeight.w600))),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// FCN-14 "Community" (lihat semua komunitas).
class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    return WmScaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Community'),
            Expanded(
              child: ListenableBuilder(
                listenable: social,
                builder: (context, _) => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(36, 16, 36, 30),
                  itemCount: social.communities.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, i) => CommunityCard(community: social.communities[i], wide: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// FCN-15 profil komunitas.
class CommunityProfileScreen extends StatelessWidget {
  const CommunityProfileScreen({super.key, required this.community});

  final Community community;

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    return WmScaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: social,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              const ScreenHeader(title: 'Community'),
              const SizedBox(height: 20),
              Center(
                child: ClipOval(
                  child: Container(
                    width: 104,
                    height: 104,
                    color: Colors.black,
                    child: Image.asset(community.logo, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Text(
                  community.name,
                  textAlign: TextAlign.center,
                  style: AppText.m(20, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text('${community.members} members', style: AppText.m(9, color: AppColors.textMuted)),
              ),
              const SizedBox(height: 16),
              Center(
                child: PillButton(
                  label: community.joined ? 'Joined' : 'Join',
                  filled: !community.joined,
                  width: 210,
                  height: 30,
                  fontSize: 13,
                  onPressed: () => social.toggleJoin(community),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: WmCard(
                  color: const Color(0xFF1C1C1E),
                  child: Text(community.description, style: AppText.m(9, color: AppColors.textSecondary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// FCN-16 profil pengguna lain (Kadadi).
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key, required this.user});

  final SocialUser user;

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    return WmScaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: social,
          builder: (context, _) {
            final following = social.isFollowing(user.id);
            final posts = social.postsBy(user.id);
            Widget infoRow(IconData icon, String label, String value) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(icon, color: AppColors.textMuted, size: 22),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: AppText.m(10, color: AppColors.textMuted)),
                          Text(value, style: AppText.m(14, weight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                );
            return ListView(
              padding: const EdgeInsets.fromLTRB(32, 10, 32, 30),
              children: [
                const Align(alignment: Alignment.centerLeft, child: WmBackButton()),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: AppText.m(30, weight: FontWeight.w700)),
                          Text(user.handle, style: AppText.m(10, color: AppColors.textMuted)),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _Count(value: '${user.friends + (following ? 1 : 0)}', label: 'Friends'),
                              const SizedBox(width: 40),
                              _Count(value: '${user.communities}', label: 'Community'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Avatar(image: user.avatar, size: 100),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: PillButton(
                        label: 'Send Message',
                        height: 30,
                        fontSize: 11,
                        onPressed: () {
                          final thread = social.chatWith(user);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => ChatScreen(thread: thread)),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: PillButton(
                        label: following ? 'Followed' : 'Follow',
                        filled: !following,
                        height: 30,
                        fontSize: 11,
                        onPressed: () => social.toggleFollow(user.id),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                WmCard(
                  padding: const EdgeInsets.fromLTRB(26, 18, 26, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.planName, style: AppText.m(17, weight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      infoRow(Icons.track_changes_rounded, 'Goal', user.goal),
                      const Divider(color: Color(0xFF3A3A3C), height: 1),
                      infoRow(Icons.calendar_today_outlined, 'Duration', user.duration),
                      const Divider(color: Color(0xFF3A3A3C), height: 1),
                      infoRow(Icons.fitness_center_rounded, 'Difficulty', user.difficulty),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Colors.white54)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text('posts', style: AppText.m(14, weight: FontWeight.w700)),
                    ),
                    const Expanded(child: Divider(color: Colors.white54)),
                  ],
                ),
                if (posts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: MessageBox(message: '${user.name} belum membuat post.'),
                  ),
                for (final p in posts) PostCard(post: p),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppText.m(17, weight: FontWeight.w700)),
        Text(label, style: AppText.m(10, color: AppColors.textSecondary)),
      ],
    );
  }
}
