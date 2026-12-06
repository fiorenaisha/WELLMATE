import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Tombol kembali bulat (Group 2025 di Figma).
class WmBackButton extends StatelessWidget {
  const WmBackButton({super.key, this.onPressed, this.light = false});

  final VoidCallback? onPressed;

  /// Versi abu terang (dipakai di layar player latihan).
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Kembali',
      child: Material(
        color: light ? const Color(0x66000000) : AppColors.backButton,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed ?? () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.chevron_left_rounded, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}

/// Tombol kuning utama (Continue, Get Started, Join Challange, ...).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 48,
    this.color = AppColors.button,
    this.textColor = Colors.black,
    this.fontSize = 15,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;
  final Color color;
  final Color textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: enabled ? color : const Color(0xFF3A3A3C),
        borderRadius: BorderRadius.circular(height / 2),
        child: InkWell(
          borderRadius: BorderRadius.circular(height / 2),
          onTap: enabled ? onPressed : null,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.black),
                  )
                : Text(
                    label,
                    style: AppText.m(
                      fontSize,
                      weight: FontWeight.w700,
                      color: enabled ? textColor : AppColors.textMuted,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Tombol pil kecil putih/hitam (Follow / Followed, Join / Joined, Share).
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.height = 30,
    this.width,
    this.fontSize = 11,
  });

  final String label;
  final VoidCallback? onPressed;

  /// true = putih dengan teks hitam, false = hitam dengan teks putih.
  final bool filled;
  final double height;
  final double? width;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: Material(
        color: filled ? Colors.white : const Color(0xFF1C1C1E),
        shape: StadiumBorder(
          side: filled ? BorderSide.none : const BorderSide(color: Color(0xFF3A3A3C)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                label,
                style: AppText.m(
                  fontSize,
                  weight: FontWeight.w700,
                  color: filled ? Colors.black : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis cahaya kuning diagonal di pojok kanan atas (Line 51 di Figma).
class GoldStreak extends StatelessWidget {
  const GoldStreak({super.key, this.opacity = 1});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GoldStreakPainter(opacity),
      ),
    );
  }
}

class _GoldStreakPainter extends CustomPainter {
  _GoldStreakPainter(this.opacity);

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final path = Path()
      ..moveTo(w * 1.02, -30)
      ..quadraticBezierTo(w * 0.86, 90, w * 0.70, 230);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 26
      ..color = AppColors.goldDark.withValues(alpha: 0.45 * opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    final core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          AppColors.primary.withValues(alpha: 0.95 * opacity),
          AppColors.goldDark.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.6, -30, w * 0.45, 270))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glow);
    canvas.drawPath(path, core);
  }

  @override
  bool shouldRepaint(covariant _GoldStreakPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Scaffold hitam dengan garis cahaya emas di belakang konten.
class WmScaffold extends StatelessWidget {
  const WmScaffold({
    super.key,
    required this.body,
    this.streak = true,
    this.bottom,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget body;
  final bool streak;
  final Widget? bottom;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      bottomNavigationBar: bottom,
      body: Stack(
        children: [
          if (streak) const Positioned.fill(child: GoldStreak()),
          Positioned.fill(child: body),
        ],
      ),
    );
  }
}

/// Header sub-halaman: tombol kembali + judul di tengah.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.trailing, this.onBack});

  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(alignment: Alignment.centerLeft, child: WmBackButton(onPressed: onBack)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.appBarTitle,
              ),
            ),
            if (trailing != null) Align(alignment: Alignment.centerRight, child: trailing),
          ],
        ),
      ),
    );
  }
}

/// Kartu gelap standar.
class WmCard extends StatelessWidget {
  const WmCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16,
    this.color = AppColors.surface,
    this.onTap,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final VoidCallback? onTap;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Toggle kuning (Fitness Tools, Reminders, Sound).
class WmSwitch extends StatelessWidget {
  const WmSwitch({super.key, required this.value, required this.onChanged, this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 50,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? AppColors.button : const Color(0xFF4A4A4C),
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar bulat: aset, file galeri, atau ikon orang abu-abu (default Figma).
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.image, this.size = 50, this.isFile = false});

  final String? image;
  final double size;
  final bool isFile;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (image == null) {
      child = Container(
        color: const Color(0xFF8E8E93),
        alignment: Alignment.bottomCenter,
        child: Icon(Icons.person_rounded, size: size * 0.95, color: const Color(0xFFD1D1D6)),
      );
    } else {
      child = WmImage(image!, isFile: isFile, fit: BoxFit.cover);
    }
    return ClipOval(child: SizedBox(width: size, height: size, child: child));
  }
}

/// Menampilkan gambar dari aset atau file (foto dari galeri).
class WmImage extends StatelessWidget {
  const WmImage(this.path, {super.key, this.isFile = false, this.fit = BoxFit.cover, this.alignment = Alignment.center});

  final String path;
  final bool isFile;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Widget error(BuildContext c, Object e, StackTrace? s) => Container(
          color: const Color(0xFF2C2C2E),
          alignment: Alignment.center,
          child: const Icon(Icons.image_not_supported_outlined, color: AppColors.textMuted),
        );
    if (isFile) {
      // Di Web (localhost Chrome), file pilihan image_picker memakai URL blob
      if (kIsWeb) {
        return Image.network(path, fit: fit, alignment: alignment, errorBuilder: error);
      }
      return Image.file(File(path), fit: fit, alignment: alignment, errorBuilder: error);
    }
    return Image.asset(path, fit: fit, alignment: alignment, errorBuilder: error);
  }
}

/// Cincin progres onboarding di kanan atas.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.progress, this.size = 38, this.stroke = 3.5});

  final double progress;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0).toDouble()),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, _) => CustomPaint(
        size: Size.square(size),
        painter: _RingPainter(value, stroke),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke);

  final double value;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final deflated = rect.deflate(stroke / 2);
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = const Color(0xFF2C2C2E);
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = AppColors.button;
    canvas.drawArc(deflated, 0, math.pi * 2, false, bg);
    canvas.drawArc(deflated, -math.pi / 2, math.pi * 2 * value, false, fg);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}

/// Kotak pesan kosong / error (pola NUT-05).
class MessageBox extends StatelessWidget {
  const MessageBox({super.key, required this.message, this.secondary, this.action});

  final String message;
  final String? secondary;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F1F),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center, style: AppText.m(12, weight: FontWeight.w500)),
          if (secondary != null) ...[
            const SizedBox(height: 14),
            Text(secondary!, textAlign: TextAlign.center, style: AppText.m(12, weight: FontWeight.w500)),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// Lingkaran centang sukses (Yey! / Check-in Succed).
class SuccessCheck extends StatelessWidget {
  const SuccessCheck({super.key, this.size = 150, this.color = AppColors.success});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.6, end: 1.0),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: size * 0.06),
        ),
        child: Icon(Icons.check_rounded, color: color, size: size * 0.62),
      ),
    );
  }
}

void showWmSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// "1 hour ago", "22 hour ago", "1 day ago" (format teks di Figma).
String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} minute${d.inMinutes == 1 ? '' : 's'} ago';
  if (d.inHours < 24) return '${d.inHours} hour ago';
  if (d.inDays < 7) return '${d.inDays} day ago';
  if (d.inDays < 30) return '${d.inDays ~/ 7} week ago';
  return '${d.inDays ~/ 30} month ago';
}

String twoDigits(int n) => n.toString().padLeft(2, '0');

String clock(DateTime t) => '${twoDigits(t.hour)}.${twoDigits(t.minute)}';

String clockAmPm(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '${twoDigits(h)}:${twoDigits(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';
}

/// Efek tekan halus (mengecil ringan saat disentuh) untuk kartu agar terasa responsif.
class TapScale extends StatefulWidget {
  const TapScale({
    super.key,
    required this.onTap,
    required this.child,
    this.scale = 0.97,
  });

  final VoidCallback onTap;
  final Widget child;
  final double scale;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
