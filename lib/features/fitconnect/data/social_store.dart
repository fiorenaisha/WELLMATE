import 'package:flutter/foundation.dart';

import '../../../core/assets.dart';

class SocialUser {
  SocialUser({
    required this.id,
    required this.name,
    this.avatar,
    this.friends = 69,
    this.communities = 1111,
    this.planName = 'Full Body Gainer',
    this.goal = 'Gain muscle',
    this.duration = '12 weeks',
    this.difficulty = 'Intermediate',
  });

  final String id;
  final String name;
  final String? avatar;
  final int friends;
  final int communities;
  final String planName;
  final String goal;
  final String duration;
  final String difficulty;

  String get handle => '@${name.toLowerCase().replaceAll(' ', '')}';
}

class Post {
  Post({
    required this.id,
    required this.authorId,
    required this.text,
    required this.createdAt,
    this.image,
    this.imageIsFile = false,
    this.likes = 12,
    this.likedByMe = false,
    this.location,
  });

  final String id;
  final String authorId;
  final String text;
  final DateTime createdAt;
  final String? image;

  /// true = path file dari galeri, false = aset bawaan.
  final bool imageIsFile;
  int likes;
  bool likedByMe;
  final String? location;
}

class Community {
  Community({
    required this.id,
    required this.name,
    required this.members,
    this.joined = false,
    this.logo = Assets.communityGymHub,
    this.description = 'welcome to group, jangan lupa selalu konsisten berolahraga',
  });

  final String id;
  final String name;
  int members;
  bool joined;
  final String logo;
  final String description;
}

class CommunityPost {
  CommunityPost({
    required this.communityName,
    required this.text,
    required this.image,
    required this.createdAt,
  });

  final String communityName;
  final String text;
  final String image;
  final DateTime createdAt;
  final List<String> replies = [];
}

class ChatMessage {
  ChatMessage({
    required this.fromMe,
    required this.text,
    required this.time,
    this.sender,
    this.senderAvatar,
    this.imagePath,
    this.activityTitle,
    this.activitySubtitle,
  });

  final bool fromMe;
  final String text;
  final DateTime time;
  final String? sender;
  final String? senderAvatar;
  final String? imagePath;

  /// Kartu aktivitas di chat komunitas ("Sunday Morning Dash").
  final String? activityTitle;
  final String? activitySubtitle;
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.title,
    required this.isCommunity,
    this.avatar,
    List<ChatMessage>? messages,
    this.unread = false,
  }) : messages = messages ?? <ChatMessage>[];

  final String id;
  final String title;
  final bool isCommunity;
  final String? avatar;
  final List<ChatMessage> messages;
  bool unread;

  String get preview {
    if (messages.isEmpty) return 'Halo...';
    final last = messages.last;
    if (last.imagePath != null && last.text.isEmpty) return 'Foto';
    return last.text;
  }

  DateTime? get lastTime => messages.isEmpty ? null : messages.last.time;
}

/// Data FitConnect (mock di memori).
///
/// Like, follow, join, kirim pesan, dan buat post berfungsi selama aplikasi
/// terbuka. Data ini belum disimpan ke server; konten awal diambil dari Figma.
class SocialStore extends ChangeNotifier {
  SocialStore() {
    _seed();
  }

  static const String meId = 'me';

  final Map<String, SocialUser> users = {};
  final List<Post> _posts = [];
  final List<Community> communities = [];
  final List<CommunityPost> communityPosts = [];
  final List<ChatThread> friendChats = [];
  final List<ChatThread> communityChats = [];
  final Set<String> _following = {};

  /// Status upload post baru (FCN-02 "loading post").
  bool uploading = false;
  double uploadProgress = 0;

  /// Id post terakhir milik pengguna (FCN-03 "You just posted").
  String? justPostedId;

  String _myName = 'Maul';

  List<Post> get posts => List.unmodifiable(_posts);
  bool isFollowing(String userId) => _following.contains(userId);
  List<SocialUser> get people =>
      users.values.where((u) => u.id != meId).toList(growable: false);

  void setMyName(String name) {
    _myName = name.isEmpty ? 'Maul' : name;
    users[meId] = SocialUser(id: meId, name: _myName);
    // Sapaan Alzan memakai nama pengguna.
    final alzan = friendChats.where((c) => c.id == 'alzan');
    if (alzan.isNotEmpty && alzan.first.messages.isNotEmpty) {
      final first = alzan.first.messages.first;
      alzan.first.messages[0] = ChatMessage(
        fromMe: false,
        text: 'Selamat pagi $_myName! Sudah siap untuk sesi gym hari ini?',
        time: first.time,
      );
    }
  }

  SocialUser user(String id) =>
      users[id] ?? SocialUser(id: id, name: id);

  void toggleFollow(String userId) {
    if (!_following.remove(userId)) _following.add(userId);
    notifyListeners();
  }

  void toggleLike(Post post) {
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;
    notifyListeners();
  }

  void toggleJoin(Community c) {
    c.joined = !c.joined;
    c.members += c.joined ? 1 : -1;
    notifyListeners();
  }

  void replyCommunityPost(CommunityPost post, String text) {
    post.replies.add(text);
    notifyListeners();
  }

  List<Post> postsBy(String userId) =>
      _posts.where((p) => p.authorId == userId).toList();

  /// Membuat post baru dengan animasi upload singkat.
  Future<void> createPost({
    required String text,
    String? imagePath,
    String? location,
    String target = 'fyp',
    String? communityName,
  }) async {
    uploading = true;
    uploadProgress = 0;
    notifyListeners();
    for (var i = 1; i <= 10; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      uploadProgress = i / 10;
      notifyListeners();
    }
    if (target == 'community' && communityName != null) {
      communityPosts.insert(
        0,
        CommunityPost(
          communityName: communityName,
          text: text,
          image: imagePath ?? Assets.postGym,
          createdAt: DateTime.now(),
        ),
      );
    }
    final post = Post(
      id: 'p${DateTime.now().microsecondsSinceEpoch}',
      authorId: meId,
      text: text,
      createdAt: DateTime.now(),
      image: imagePath,
      imageIsFile: imagePath != null,
      likes: 0,
      location: location,
    );
    _posts.insert(0, post);
    justPostedId = post.id;
    uploading = false;
    notifyListeners();
  }

  void sendMessage(ChatThread thread, {String text = '', String? imagePath}) {
    if (text.trim().isEmpty && imagePath == null) return;
    thread.messages.add(ChatMessage(
      fromMe: true,
      text: text.trim(),
      time: DateTime.now(),
      imagePath: imagePath,
    ));
    notifyListeners();
  }

  ChatThread chatWith(SocialUser user) {
    final existing = friendChats.where((c) => c.id == user.id);
    if (existing.isNotEmpty) return existing.first;
    final thread = ChatThread(
      id: user.id,
      title: user.name,
      isCommunity: false,
      avatar: user.avatar,
    );
    friendChats.insert(0, thread);
    notifyListeners();
    return thread;
  }

  void markRead(ChatThread thread) {
    if (!thread.unread) return;
    thread.unread = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------- seed --

  void _seed() {
    final now = DateTime.now();
    void addUser(String id, String name, {String? avatar, int friends = 69, int communities = 1111}) {
      users[id] = SocialUser(
        id: id,
        name: name,
        avatar: avatar,
        friends: friends,
        communities: communities,
      );
    }

    users[meId] = SocialUser(id: meId, name: _myName);
    addUser('ahmad', 'Ahmad', friends: 52, communities: 12);
    addUser('kadadi', 'Kadadi');
    addUser('fahmi', 'Fahmi', friends: 31, communities: 4);
    addUser('desta', 'Desta', friends: 18, communities: 3);
    addUser('izana', 'Izana', friends: 44, communities: 7);
    addUser('izanna', 'Izanna Kebumen', friends: 20, communities: 2);
    addUser('zidni', 'Zidni', friends: 75, communities: 9);
    addUser('ziki', 'Ziki', friends: 12, communities: 1);
    addUser('ridho', 'Ridho', friends: 40, communities: 5);
    addUser('fay', 'Fay', friends: 23, communities: 3);
    addUser('rafif', 'Rafif anak Dosen', friends: 66, communities: 8);
    addUser('ananda', 'Ananda', friends: 9, communities: 2);
    addUser('alzan', 'Alzan', avatar: Assets.avatarRunner, friends: 88, communities: 6);
    addUser('raihan', 'Raihan', friends: 27, communities: 3);

    _posts.addAll([
      Post(
        id: 'p1',
        authorId: 'ahmad',
        text: 'Bismillah Day-1 nge Gym lagi :)',
        createdAt: now.subtract(const Duration(hours: 1)),
        image: Assets.postGym,
      ),
      Post(
        id: 'p2',
        authorId: 'kadadi',
        text: 'Konsisten lari. SEMANGAT!!',
        createdAt: now.subtract(const Duration(hours: 22)),
        image: Assets.postRun,
      ),
      Post(
        id: 'p3',
        authorId: 'fahmi',
        text: 'Lari pagi bersama komunitas Ngagel Wenak!',
        createdAt: now.subtract(const Duration(days: 1)),
        image: Assets.postRun,
        likes: 8,
      ),
      Post(
        id: 'p4',
        authorId: 'desta',
        text: 'tetap semangat walau cuma punya alat seadanya',
        createdAt: now.subtract(const Duration(days: 7)),
        image: Assets.postGym,
        likes: 21,
      ),
      Post(
        id: 'p5',
        authorId: 'izana',
        text: 'Resep makanan dari Wellmate!',
        createdAt: now.subtract(const Duration(days: 30)),
        image: Assets.foodTunaBowl,
        likes: 34,
      ),
    ]);

    communities.addAll([
      Community(id: 'c1', name: 'Bapak-bapak Sehat Keputih', members: 57),
      Community(id: 'c2', name: 'Manyar Josjis', members: 57),
      Community(id: 'c3', name: 'Otot Keputih', members: 42),
      Community(id: 'c4', name: 'Gym Manyar', members: 88),
      Community(id: 'c5', name: 'Keputih Sehat', members: 31),
    ]);

    communityPosts.addAll([
      CommunityPost(
        communityName: 'Otot Keputih',
        text: 'Workout bersama',
        image: Assets.postGym,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      CommunityPost(
        communityName: 'Gym Manyar',
        text: 'Josjis BOLO!!',
        image: Assets.postRun,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      CommunityPost(
        communityName: 'Kadapik',
        text: 'Bismillah Day-1 nge Gym lagi :)',
        image: Assets.postCoffee,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ]);

    final today = DateTime(now.year, now.month, now.day);
    communityChats.addAll([
      ChatThread(
        id: 'keputih-sehat',
        title: 'Keputih Sehat',
        isCommunity: true,
        messages: [
          ChatMessage(
            fromMe: false,
            sender: 'Ridho',
            text: 'Halo...',
            time: today.add(const Duration(hours: 5, minutes: 23)),
          ),
        ],
      ),
      ChatThread(
        id: 'will-menur',
        title: 'Will Menur',
        isCommunity: true,
        avatar: Assets.logo,
        unread: true,
        messages: [
          ChatMessage(
            fromMe: false,
            sender: 'Sarah J.',
            senderAvatar: Assets.avatarWoman,
            text: "Who's hitting the 5 AM HIIT session tomorrow? Need some accountability partners! 🔥",
            time: today.add(const Duration(hours: 20, minutes: 42)),
          ),
          ChatMessage(
            fromMe: true,
            text: "I'm in! Aiming to beat my previous heart rate peak. See you there Sarah.",
            time: today.add(const Duration(hours: 20, minutes: 50)),
          ),
          ChatMessage(
            fromMe: false,
            sender: 'Marcus V.',
            senderAvatar: Assets.avatarRunner,
            text: 'Just smashed my Sunday run. The new pacing feature in WELLMATE is a game changer.',
            time: today.add(const Duration(hours: 21, minutes: 15)),
            activityTitle: 'Sunday Morning Dash',
            activitySubtitle: '8.2 Miles • 42:15 Min',
          ),
          ChatMessage(
            fromMe: false,
            sender: 'Elena K.',
            text: 'Insane pace Marcus! Keep it up 👊',
            time: today.add(const Duration(hours: 21, minutes: 18)),
          ),
        ],
      ),
      ChatThread(
        id: 'manukan-woke',
        title: 'Manukan Woke',
        isCommunity: true,
        messages: [
          ChatMessage(
            fromMe: false,
            sender: 'Fay',
            text: 'Halo...',
            time: today.add(const Duration(hours: 5, minutes: 23)),
          ),
        ],
      ),
    ]);

    friendChats.addAll([
      ChatThread(
        id: 'raihan',
        title: 'Raihan',
        isCommunity: false,
        messages: [
          ChatMessage(
            fromMe: false,
            text: 'Halo...',
            time: today.add(const Duration(hours: 5, minutes: 23)),
          ),
        ],
      ),
      ChatThread(
        id: 'alzan',
        title: 'Alzan',
        isCommunity: false,
        avatar: Assets.avatarRunner,
        unread: true,
        messages: [
          ChatMessage(
            fromMe: false,
            text: 'Selamat pagi $_myName! Sudah siap untuk sesi gym hari ini?',
            time: today.add(const Duration(hours: 8, minutes: 5)),
          ),
          ChatMessage(
            fromMe: true,
            text: 'Siap dong bro! Gue baru aja post update di FYP. Sampai ketemu di Fit Hub!',
            time: today.add(const Duration(hours: 8, minutes: 5)),
          ),
          ChatMessage(
            fromMe: false,
            text: 'Mantap! 🔥',
            time: today.add(const Duration(hours: 8, minutes: 6)),
          ),
        ],
      ),
      ChatThread(
        id: 'zidni',
        title: 'Zidni',
        isCommunity: false,
        messages: [
          ChatMessage(
            fromMe: false,
            text: 'Halo...',
            time: today.add(const Duration(hours: 5, minutes: 23)),
          ),
        ],
      ),
    ]);
  }
}
