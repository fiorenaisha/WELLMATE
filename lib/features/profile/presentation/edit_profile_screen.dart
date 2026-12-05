import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../auth/data/user_profile.dart';
import '../../auth/presentation/welcome_screen.dart';

/// PRF-02 Edit Profile. Setiap baris membuka editor kecil.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _date(DateTime? d) => d == null ? '-' : '${d.day} ${_months[d.month - 1]} ${d.year}';

  Future<void> _editText(
    BuildContext context, {
    required String title,
    required String initial,
    required void Function(UserProfile p, String v) apply,
    bool numeric = false,
    String? suffix,
    String? Function(String v)? validate,
  }) async {
    final controller = TextEditingController(text: initial);
    String? error;
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: AppText.i(15),
            keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            inputFormatters: numeric ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))] : null,
            decoration: InputDecoration(suffixText: suffix, errorText: error),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            TextButton(
              onPressed: () {
                final v = controller.text.trim();
                final e = validate?.call(v);
                if (e != null) {
                  setLocal(() => error = e);
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (value == null || !context.mounted) return;
    await AppScope.of(context).auth.updateProfile((p) => apply(p, value));
  }

  Future<void> _editChoice(
    BuildContext context, {
    required String title,
    required List<String> options,
    required String current,
    required void Function(UserProfile p, String v) apply,
  }) async {
    final value = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Text(title, style: AppText.m(16, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final o in options)
              ListTile(
                title: Text(o, style: AppText.i(15)),
                trailing: o == current ? const Icon(Icons.check_rounded, color: AppColors.button) : null,
                onTap: () => Navigator.pop(ctx, o),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (value == null || !context.mounted) return;
    await AppScope.of(context).auth.updateProfile((p) => apply(p, value));
  }

  Future<void> _editBirthday(BuildContext context, UserProfile user) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: user.birthday ?? DateTime(now.year - 20),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 8, now.month, now.day),
    );
    if (picked == null || !context.mounted) return;
    await AppScope.of(context).auth.updateProfile((p) {
      p.birthday = picked;
      var age = now.year - picked.year;
      if (now.month < picked.month || (now.month == picked.month && now.day < picked.day)) age--;
      p.age = age;
    });
  }

  Future<void> _pickAvatar(BuildContext context) async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
      if (file == null || !context.mounted) return;
      await AppScope.of(context).auth.updateProfile((p) => p.avatarPath = file.path);
    } catch (_) {
      if (context.mounted) showWmSnack(context, 'Tidak bisa membuka galeri. Periksa izin akses foto.');
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Akun, profil, riwayat latihan, dan progres challenge di perangkat ini akan dihapus permanen. '
          'Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Akun', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await AppScope.of(context).auth.deleteAccount();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return ListenableBuilder(
      listenable: services.auth,
      builder: (context, _) {
        final user = services.auth.currentUser;
        if (user == null) return const Scaffold(backgroundColor: AppColors.background);
        String weightText(double kg) => '${kg.toStringAsFixed(1)} kg';
        String? numberRange(String v, double min, double max) {
          final n = double.tryParse(v.replaceAll(',', '.'));
          if (n == null || n < min || n > max) return 'Masukkan angka $min–$max';
          return null;
        }

        final rows = <_Row>[
          _Row('Edit Profile', user.displayName, () => _editText(
                context,
                title: 'Nama',
                initial: user.name,
                validate: (v) => v.length < 2 ? 'Minimal 2 huruf' : null,
                apply: (p, v) {
                  p.name = v;
                  services.social.setMyName(v);
                },
              )),
          _Row('Gender', user.gender, () => _editChoice(
                context,
                title: 'Gender',
                options: const ['Female', 'Male', 'Other'],
                current: user.gender,
                apply: (p, v) => p.gender = v,
              )),
          _Row('Birthday', _date(user.birthday), () => _editBirthday(context, user)),
          _Row('Height', '${user.heightCm} cm', () => _editText(
                context,
                title: 'Height',
                initial: '${user.heightCm}',
                numeric: true,
                suffix: 'cm',
                validate: (v) => numberRange(v, 100, 250),
                apply: (p, v) => p.heightCm = double.parse(v.replaceAll(',', '.')).round(),
              )),
          _Row('Weight', weightText(user.weightKg), () => _editText(
                context,
                title: 'Weight',
                initial: user.weightKg.toStringAsFixed(1),
                numeric: true,
                suffix: 'kg',
                validate: (v) => numberRange(v, 25, 300),
                apply: (p, v) {
                  final kg = double.parse(v.replaceAll(',', '.'));
                  p.weightKg = kg;
                  services.activity.addWeight(kg);
                },
              )),
          _Row('Goal', user.goal, () => _editChoice(
                context,
                title: 'Goal',
                options: const ['Gain muscle', 'Lose weight'],
                current: user.goal,
                apply: (p, v) => p.goal = v,
              )),
        ];

        return WmScaffold(
          streak: false,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 30),
              children: [
                const ScreenHeader(title: 'Edit Profile'),
                const SizedBox(height: 30),
                Center(
                  child: GestureDetector(
                    onTap: () => _pickAvatar(context),
                    child: Stack(
                      children: [
                        Avatar(image: user.avatarPath, isFile: user.avatarPath != null, size: 70),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 2),
                            ),
                            child: const Icon(Icons.edit_rounded, size: 12, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 34),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < rows.length; i++)
                          InkWell(
                            onTap: rows[i].onTap,
                            child: Container(
                              height: 62,
                              padding: const EdgeInsets.symmetric(horizontal: 22),
                              decoration: BoxDecoration(
                                border: i == rows.length - 1
                                    ? null
                                    : const Border(bottom: BorderSide(color: Color(0xFF262626))),
                              ),
                              child: Row(
                                children: [
                                  Text(rows[i].label, style: AppText.m(13, weight: FontWeight.w700)),
                                  const Spacer(),
                                  Text(rows[i].value, style: AppText.m(12, color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 80),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(user.email, style: AppText.m(12, weight: FontWeight.w500)),
                    const SizedBox(width: 12),
                    const Icon(Icons.mail_outline_rounded, size: 20, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: () => _deleteAccount(context),
                    child: Text('Delete Account', style: AppText.m(11, color: AppColors.textMuted)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Row {
  const _Row(this.label, this.value, this.onTap);
  final String label;
  final String value;
  final VoidCallback onTap;
}
