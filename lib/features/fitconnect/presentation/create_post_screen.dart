import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/social_store.dart';

/// Create post (FCN-09 s.d. FCN-12).
/// [target]: 'fyp' (For Your Page), 'community', atau 'friend'.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, required this.target});

  final String target;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _caption = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _imagePath;
  String? _location;
  String? _audio;
  String? _community;
  SocialUser? _friend;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
      if (file != null && mounted) setState(() => _imagePath = file.path);
    } catch (_) {
      if (mounted) showWmSnack(context, 'Tidak bisa membuka galeri. Periksa izin akses foto.');
    }
  }

  Future<void> _addLocation() async {
    final controller = TextEditingController(text: _location ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambahkan lokasi'),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppText.i(14),
          decoration: const InputDecoration(hintText: 'mis. Gym Manyar, Surabaya'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    // Controller tidak di-dispose di sini: dialog masih beranimasi keluar.
    if (value != null && mounted) setState(() => _location = value.isEmpty ? null : value);
  }

  Future<void> _addAudio() async {
    const tracks = ['Workout Beats', 'Morning Run', 'Chill Stretch', 'Power Lift'];
    final value = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('Tambahkan audio', style: AppText.m(16, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final t in tracks)
              ListTile(
                leading: const Icon(Icons.music_note_rounded, color: AppColors.button),
                title: Text(t, style: AppText.i(14)),
                trailing: _audio == t ? const Icon(Icons.check_rounded, color: AppColors.button) : null,
                onTap: () => Navigator.pop(ctx, t),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (value != null && mounted) setState(() => _audio = value);
  }

  Future<void> _post() async {
    final social = AppScope.of(context).social;
    final text = _caption.text.trim();
    if (text.isEmpty && _imagePath == null) {
      showWmSnack(context, 'Tambahkan foto atau keterangan terlebih dahulu.');
      return;
    }
    if (widget.target == 'friend') {
      final friend = _friend;
      if (friend == null) {
        showWmSnack(context, 'Pilih teman yang akan dikirimi post.');
        return;
      }
      final thread = social.chatWith(friend);
      social.sendMessage(thread, text: text, imagePath: _imagePath);
      Navigator.of(context).pop(true);
      showWmSnack(context, 'Post terkirim ke ${friend.name}.');
      return;
    }
    if (widget.target == 'community' && _community == null) {
      showWmSnack(context, 'Pilih komunitas tujuan.');
      return;
    }
    final caption = _audio == null ? text : '$text ♪ $_audio'.trim();
    // Upload berjalan di belakang; FYP menampilkan "loading post" lalu "You just posted".
    social.createPost(
      text: caption,
      imagePath: _imagePath,
      location: _location,
      target: widget.target,
      communityName: _community,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final social = AppScope.of(context).social;
    return WmScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(32, 10, 32, 30),
          children: [
            const Align(alignment: Alignment.centerLeft, child: WmBackButton()),
            const SizedBox(height: 50),
            Text('Content', style: AppText.m(15, weight: FontWeight.w700)),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                label: 'Pilih foto',
                child: GestureDetector(
                  onTap: _pickImage,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 150,
                      height: 150,
                      color: const Color(0xFF2A2A2A),
                      child: _imagePath == null
                          ? const Icon(Icons.add_rounded, size: 50, color: Colors.white)
                          : WmImage(_imagePath!, isFile: true),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.target == 'community') ...[
              const SizedBox(height: 22),
              Text('Community', style: AppText.m(15, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in social.communities)
                    ChoiceChip(
                      label: Text(c.name, style: AppText.m(11, weight: FontWeight.w600, color: _community == c.name ? Colors.black : Colors.white)),
                      selected: _community == c.name,
                      selectedColor: AppColors.button,
                      backgroundColor: const Color(0xFF2A2A2A),
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _community = c.name),
                    ),
                ],
              ),
            ],
            if (widget.target == 'friend') ...[
              const SizedBox(height: 22),
              Text('Kirim ke', style: AppText.m(15, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final u in social.people.take(8))
                    ChoiceChip(
                      label: Text(u.name, style: AppText.m(11, weight: FontWeight.w600, color: _friend?.id == u.id ? Colors.black : Colors.white)),
                      selected: _friend?.id == u.id,
                      selectedColor: AppColors.button,
                      backgroundColor: const Color(0xFF2A2A2A),
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _friend = u),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            Text('Caption', style: AppText.m(15, weight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(
              controller: _caption,
              minLines: 4,
              maxLines: 6,
              maxLength: 280,
              style: AppText.m(12),
              decoration: AppTheme.filledField(
                hint: 'Tambahkan Keterangan...',
                fill: const Color(0xFF2A2A2A),
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 8),
            _OptionRow(
              icon: Icons.music_note_outlined,
              label: _audio == null ? 'Tambahkan audio' : 'Audio: $_audio',
              onTap: _addAudio,
            ),
            _OptionRow(
              icon: Icons.place_outlined,
              label: _location == null ? 'Tambahkan lokasi' : _location!,
              onTap: _addLocation,
            ),
            const SizedBox(height: 22),
            PrimaryButton(label: 'Post', height: 44, onPressed: _post),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.m(11, weight: FontWeight.w600)),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
